source(here::here("R", "config.R"))
source(here("R", "utils.R"))
diorisis_table  <- readRDS(file.path(PROCESSED_DIR, "diorisis.rds"))
sum_table  <- readRDS(file.path(PROCESSED_DIR, "sum_table.rds"))
