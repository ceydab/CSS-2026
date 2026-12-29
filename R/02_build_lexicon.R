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
  distinct(lemma, meaning, group)
write.csv(lexicon_df, file.path(LEXICON_DIR, "llm_candidates.csv"), row.names = FALSE, fileEncoding = "UTF-8")
