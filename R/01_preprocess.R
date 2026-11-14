source(here::here("R", "config.R"))
source(here::here("R", "utils.R"))
library(xml2)
library(tibble)
library(tidyverse)

gr_files <- list.files(path = SOURCE_GREEK)


parse_text <- function(path){
  doc <- read_xml(file.path(SOURCE_GREEK, path))
  metadata <- tibble(
    filename = basename(path),
    author = xml_text(xml_find_first(doc, "//author")),
    title  = xml_text(xml_find_first(doc, "//title")),
    genre  = xml_text(xml_find_first(doc, "//genre")),
  )
  sentences <- xml_find_all(doc, "//sentence")

  toks <- 
    map_dfr(sentences, function(s) {
    words  <- xml_find_all(s, ".//word")
    lemmas  <- xml_find_all(words, ".//lemma")
    tibble(
        filename = basename(path),
        sentence_id  = xml_attr(s, "id"),
        location = xml_attr(s, "location"),
        tok_id   = as.integer(xml_attr(words, "id")),
        form     = xml_attr(words, "form"),
        lemma    = xml_attr(lemmas, "entry"),
        pos      = xml_attr(lemmas, "POS")
  )
  })
  list(metadata = metadata, toks = toks)
}

diorisis_table <- map(gr_files, parse_text)
saveRDS(diorisis_table, file.path(PROCESSED_DIR, "diorisis.rds"))