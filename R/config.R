library(here)
library(logger)
library(jsonlite)
library(quanteda)
library(dplyr)
library(ggplot2)
# install.packages("tidyllm")
library("tidyllm")
# install.packages("tidyr")
library("tidyr")
# install.packages("data.table")
library("data.table")
# PATHS
RAW_DIR        <- here("data", "raw")
PROCESSED_DIR  <- here("data", "processed")
RESULTS_DIR    <- here("results")
LEXICON_DIR    <- here("lexicon")
LEXICON_FILE    <- here("lexicon", "lexicon.csv")
LABELS_DIR      <- here("annotation")
LABELS_FILE     <- here("annotation", "labels.csv")
LOG_FILE       <- here("pipeline.log")
SOURCE_GREEK   <- here(RAW_DIR, "diorisis")

# SET SEED
SEED <- 42
set.seed(SEED)

#LOG FUNCTION
log_appender(appender_tee(LOG_FILE))


# # Column names used throughout the passage table
# COL_ID    <- "passage_id"
# COL_GREEK <- "greek"
# COL_ENG   <- "english"

# # Analysis settings
# WINDOW_SIZE   <- 8        # words either side for collocations/KWIC
# MIN_FREQ      <- 5        # ignore lemmas rarer than this
# PER_N_TOKENS  <- 10000    # normalize frequencies per 10,000 tokens
# SAMPLE_SIZE   <- 400      # passages to hand-annotate

# # Categories (keeps spelling consistent between annotation and analysis)
# GENRES  <- c("epic", "tragedy", "comedy", "lyric", "philosophy", "history")
# STANCES <- c("endorses", "criticizes", "mocks", "neutral", "absent")
# SPEAKERS <- c("author", "character", "reported_doctrine")