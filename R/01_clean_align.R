source(here::here("R", "config.R"))
source(here::here("R", "utils.R"))

SOURCE_GREEK


gr_files <- dir(path = SOURCE_GREEK, pattern = NULL, all.files = FALSE,
           full.names = FALSE, recursive = FALSE,
           ignore.case = FALSE, include.dirs = FALSE, no.. = FALSE)

