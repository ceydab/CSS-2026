source(here::here("R", "config.R"))
source(here("R", "utils.R"))

diorisis_table  <- readRDS(file.path(PROCESSED_DIR, "diorisis.rds"))


#Check if the manual seeds make sense and arrange it
seeds <- read.csv(file.path(LEXICON_DIR, "seeds.csv"))
seeds$lemma

class(diorisis_table[[1]]$toks$lemma)
class(seeds$lemma)
class(seeds)
class(diorisis_table)
# total frequency and number of distinct authors using it
# the surface forms Diorisis attached to it
# whether it appears at all

all_lemmas_1_820 <- unique(unlist(
  lapply(1:820, function(i) diorisis_table[[i]]$toks$lemma),
  use.names = FALSE
))

exists_in_any <- seeds$lemma %in% all_lemmas_1_820

seeds$in_diorisis <- seeds$lemma %in% all_lemmas_1_820


presence_mat <- sapply(1:820, function(i) {
  seeds$lemma %in% diorisis_table[[i]]$toks$lemma
})

# Optional: name rows and columns for readability
rownames(presence_mat) <- seeds$lemma
colnames(presence_mat) <- paste0("idx_", 1:820)






#Step2: llm integration with tidyllm and ollama
ls("package:tidyllm", pattern="ollama")
#  "ollama"                "ollama_chat"           "ollama_delete_model"   "ollama_download_model" "ollama_embedding"      "ollama_list_models"    "send_ollama_batch"  

# ollama_download_model("ilsp/llama-krikri-8b-instruct")

seeds_str <- paste(seeds$lemma, collapse = ", ")

prompts <- lapply(1:820, function(i){
    capped_lemmas <- head(diorisis_table[[i]]$toks$lemma, 500)
    prompt_text <-paste0("Given the lemmas for the Greek text lemmas, pick the lemmas to create a lexicon that can be used to view how animals and vegan/vegetarian ideas are represented in the ancient Greek texts.
                          Classify the picked lemmas into following groups: sacrifice_killing, flesh_eating, abstention , domestication, hunting, wild_animals. 
                          Return the unique lemma, the meaning of the word, and the group of the word as a list.\n", 

                          "The seed lemmas are: ", seeds_str, ". You can use this as a starting base. \n", 
                          
                          "The Greek text lemmas are: ",paste(capped_lemmas, collapse = ",")
                        )
                        llm_message(prompt_text)
  }

)

lexicon_schema <- tidyllm_schema(
  name = "lexicon_entries",
  entries = field_object(
    .description = "List of unique lemmas with their meaning and group",
    lemma = field_chr("The unique lemma"),
    meaning = field_chr("The meaning of the word"),
    group = field_chr("The group or category of the word"),
    .vector = TRUE
  )
)


responses <- lapply(1:820, function(i) {
  tryCatch({
    response <- ollama_chat(prompts[[i]], .model = "ilsp/llama-krikri-8b-instruct", .json_schema = lexicon_schema, .timeout = 180, .max_tries = 1) 
    as.data.frame(get_reply_data(response)$entries)
      }, error = function(e) {
    message(sprintf("Error on item %d: %s", i, conditionMessage(e)))
    NULL
  })
})

lexicon_df <- bind_rows(responses) |>
  distinct(lemma, group, .keep_all = TRUE)
write.csv(lexicon_df, file.path(LEXICON_DIR, "llm_candidates.csv"), row.names = FALSE, fileEncoding = "UTF-8")


#observe lexicon

#categories
unique(lexicon_df$group)

rename_list_gen <- c("general_animal_terms",  "general_animal",  "general_animals", "general", "domestication, wild_animals", "domestication,wild_animals")
rename_list_dom <- c("related_to_domestic_animals","vegan/vegetarian products", "vegetarian","vegan/vegetarian alternatives",
  "vegan_products", "related_to_vegetarianism", "vegan_related" ,"vegetarian_ingredients", "vegetarian_dairy", "vegetarian_related", 
  "vegetarian_associated", "vegetarian/vegan alternatives", "abstention, domestication", "abstention,flesh_eating", "domestication, abstention", 
  "domestication, flesh_eating", "domestication,flesh_eating", "flesh_eating, domestication", "flesh_eating,domestication")
rename_list_flesh <- c("flesh_eating, sacrifice_killing", "flesh_eating,sacrifice_killing","potential vegan term (context-dependent)",
  "wild_animals (sea creatures)", "can be related to eating habits", "flesh_eating,abstention", "flesh_eating, abstention")
rename_list_hunt <- c("hunting, wild_animals", "hunting,wild_animals","sacrifice_killing,wild_animals")
rename_list_sacr <- c("sacrifice_killing, hunting", "sacrifice_killing, flesh_eating")

lexicon_df$group <- case_when(
  lexicon_df$group %in% rename_list_gen ~ "general_animal_term",
  lexicon_df$group %in% rename_list_dom ~ "domestication",
  lexicon_df$group %in% rename_list_flesh ~ "flesh_eating",
  lexicon_df$group %in% rename_list_hunt ~ "hunting",
  lexicon_df$group %in% rename_list_sacr ~ "sacrifice_killing",
  .default = lexicon_df$group
)

log_info(sprintf("Number of categories: %s", length(unique(lexicon_df$group))))



#DUPLICATE HANDLING

#remove complete duplicates
lexicon_df <- lexicon_df |>
  distinct(lemma, group, .keep_all = TRUE)



#lemma same, category different
sum(duplicated(lexicon_df$lemma))
df_duplicates <- lexicon_df %>%
  mutate(orig_row = row_number()) %>%
  add_count(lemma, name = "n_occurrences") %>%
  filter(n_occurrences > 1) %>%
  arrange(lemma)
df_duplicates

removables <- c(30,238,409,288,489,239,254,425,201,408,315,101,144,209,232, 430, 159,51,183,406,487,482,98,166,198,258,275,414,29,
                34,38,132,436,427,360,416, 26,251,162,192,347,142,518,466,139,398,384,28,307,327,82,169,230,488,375,463,236,385,
                308,410,323,88,106,207,455,40,405,300,85,517,394,128,426,189,249,39,110,147,442,54,74,79,255,103,211,346,273,
                334,486,170,188,342,419,449,505,117,362,321,383,27,225,235,393,237,341,186)

indices <- c(266,109,146)
new_categories <- c("general_animal_term", "general_animal_term", "general_animal_term")


lexicon_df <- lexicon_df %>%
  mutate(group = replace(group, indices, new_categories)) %>%
  slice(-removables)


log_info("Lexicon created.")
write.csv(lexicon_df, file.path(LEXICON_DIR, "lexicon.csv"), row.names = FALSE, fileEncoding = "UTF-8")
