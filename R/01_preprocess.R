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


#some parts take long, to test whether the code runs, i suggest using only a portion of the data.
#to test only for the results without waiting for the creation, the below code is commented out.
#pipeline.log can be provided on request
#the created table is already provided in data/processed

#use gr_files[300:500] to pick range as it is one of the quick ranges
diorisis_table <- imap(gr_files, function(path, idx) {
  if (idx%%50 ==0){
      log_info("{idx} items completed.")
    }
  tryCatch({
    parse_text(path)
  }, error = function(e) {
    log_error(sprintf("Error at index %d in file: %s", idx, path))
    NULL #dont save this line to the table
  })
})

diorisis_table <- compact(diorisis_table) #remove null

saveRDS(diorisis_table, file.path(PROCESSED_DIR, "diorisis.rds"))


#one file failed. it has missing data. index 223 in file: Demosthenes (0014) - κατὰ Μειδίου περὶ τοῦ Κονδύλου (021).xml
