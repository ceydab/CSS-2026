source(here::here("R", "config.R"))
source(here("R", "utils.R"))
diorisis_table  <- readRDS(file.path(PROCESSED_DIR, "diorisis.rds"))
lexicon <- read.csv(file.path(LEXICON_DIR, "lexicon.csv"))