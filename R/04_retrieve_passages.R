source(here::here("R", "config.R"))
source(here("R", "utils.R"))
diorisis_table  <- readRDS(file.path(PROCESSED_DIR, "diorisis.rds"))
sum_table  <- readRDS(file.path(PROCESSED_DIR, "sum_table.rds"))


# obtain sentence ranges to extract as passages

sentences <- sum_table$sentences








#create retrieval passages table, book_id, passage_id, sentence_range, passage
# retrievals <-
