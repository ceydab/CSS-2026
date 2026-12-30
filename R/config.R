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
# install.packages("topicmodels")
library(topicmodels)
# install.packages("tm")
library(tm)
# PATHS
RAW_DIR        <- here("data", "raw")
PROCESSED_DIR  <- here("data", "processed")
RESULTS_DIR    <- here("results")
LEXICON_DIR    <- here("lexicon")
LEXICON_FILE    <- here("lexicon", "lexicon.csv")
LOG_FILE       <- here("pipeline.log")
SOURCE_GREEK   <- here(RAW_DIR, "diorisis")

# SET SEED
SEED <- 42
set.seed(SEED)

#LOG FUNCTION
log_appender(appender_tee(LOG_FILE))
