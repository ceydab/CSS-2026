source(here::here("R", "config.R"))
source(here::here("R", "utils.R"))

passages<- readRDS(file.path(PROCESSED_DIR, "retrieved_passages.rds"))

corp <- corpus(passages, text_field = "passage", docid_field = "passage_id")

toks <- corp |>
  tokens(remove_punct = TRUE, remove_numbers = TRUE) |>
  tokens_select(min_nchar = 2)


passage_dfm <- dfm(toks) |>
  dfm_trim(min_termfreq = 1, min_docfreq = 0.2
           )

passage_dfm <- passage_dfm[ntoken(passage_dfm) > 0, ]

dtm <- convert(passage_dfm, to = "topicmodels")

lda.model <- LDA(dtm, k = 2, control = list(seed = SEED))

terms(lda.model, 5)                 # top words per topic
topic_mix <- posterior(lda.model)$topics   # soft membership per passage
