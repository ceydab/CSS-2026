source(here::here("R", "config.R"))
source(here::here("R", "utils.R"))

lexicon <- read.csv(file.path(LEXICON_DIR, "lexicon.csv"))

author <- diorisis_table[[i]]$metadata$author
genre <- diorisis_table[[i]]$metadata$genre

all_lemmas_1_820 <- unique(unlist(
  lapply(1:820, function(i) diorisis_table[[i]]$toks$lemma),
  use.names = FALSE
))

exists_in_any <- lexicon$lemma %in% all_lemmas_1_820

lexicon$in_diorisis <- lexicon$lemma %in% all_lemmas_1_820


presence_mat <- sapply(1:820, function(i) {
  lexicon$lemma %in% diorisis_table[[i]]$toks$lemma
})

# Optional: name rows and columns for readability
rownames(presence_mat) <- lexicon$lemma
colnames(presence_mat) <- paste0("idx_", 1:820)

