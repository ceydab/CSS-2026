source(here::here("R", "config.R"))
source(here("R", "utils.R"))
diorisis_table  <- readRDS(file.path(PROCESSED_DIR, "diorisis.rds"))

keep_pos <- c("noun", "verb", "adjective")
sentence_tuple <- lapply(1:820, function(i) {
  item <- diorisis_table[[i]]$toks
  item <- item[item$pos %in% keep_pos,]
  pos <- item$pos

  split(item$lemma, factor(item$sentence_id, levels = unique(item$sentence_id)))
})

sum_table  <- readRDS(file.path(PROCESSED_DIR, "sum_table.rds"))
# obtain sentence ranges to extract as passages

sentences <- sum_table$sentences

#FAKE
list1<-list(list(1,10),list(5,6))
list2<-list(list(6,7))
sentence_range <- c(list(book1=list1, book2=list2))


log_info("Sentence range list created. ")
#create retrieval passages table, book_id, passage_id, sentence_range, passage
#GUIDE
#book <- sentence_range[[i]]
#sentence_range <- sentence_range[[i]][[k]]
#sentence_range_begin <- sentence_range[[i]][[k]][1]
#sentence_range_end <- sentence_range[[i]][[k]][2]
#lemma <- sentence_tuple[[1]] for book1
#sentenceforsentenceidi<-   sentence_tuple[[1]][[as.character(i)]]

retrieved_passages <- rbindlist(lapply(1:2, function(i){
  
  passages <- rbindlist(lapply(1:length(sentence_range[[i]]), function(k){
    sentence_id <- sentence_range[[i]][[k]][[1]]
    passage <- ""
    while (sentence_id <= sentence_range[[i]][[k]][[2]]){
        passage <- paste0(passage,paste0(sentence_tuple[[i]][[as.character(sentence_id)]], collapse = " "))
        sentence_id <- sentence_id+1
    }
    c(
      list(
        passage_id = paste0(i,k),
        book_name = diorisis_table[[i]]$metadata$filename,
        author  = diorisis_table[[i]]$metadata$author,
        genre   = diorisis_table[[i]]$metadata$genre,
        sentence_range = paste(as.character(sentence_range[[i]][[k]]), collapse = "-"),
        passage = passage        
      )
    )

  }), fill = TRUE)
}), fill = TRUE)
log_info("Passage extraction completed.")

saveRDS(retrieved_passages, file.path(PROCESSED_DIR, "retrieved_passages.rds"))
log_info("File saved.")
