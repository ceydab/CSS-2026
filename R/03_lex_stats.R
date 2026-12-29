source(here::here("R", "config.R"))
source(here::here("R", "utils.R"))

lexicon <- read.csv(file.path(LEXICON_DIR, "lexicon.csv"))
diorisis_table  <- readRDS(file.path(PROCESSED_DIR, "diorisis.rds"))




# Create tables with category counts. A general table, a table grouped by authors, a table grouped by genre.
categories <- unique(lexicon$group)
category_map <- setNames(lexicon$group, lexicon$lemma)

sum_table <- rbindlist(lapply(1:820, function(i){
  all_tokens <- unlist(diorisis_table[[i]]$toks$lemma, use.names = FALSE)
  mapped <- category_map[all_tokens]

  counts <- table(factor(group_map[all_tokens], levels = categories))
  matched <- !is.na(mapped)


  book_id <- diorisis_table[[i]]$metadata$filename
  author <- diorisis_table[[i]]$metadata$author
  genre <- diorisis_table[[i]]$metadata$genre
  tokens <- nrows(diorisis_table[[i]]$toks)

  c(
      list(
        book_id = diorisis_table[[i]]$metadata$filename,
        author  = diorisis_table[[i]]$metadata$author,
        genre   = diorisis_table[[i]]$metadata$genre,
        tokens  = nrow(diorisis_table[[i]]$toks)
        sentences = list(diorisis_table[[i]]$toks[matched])
      ),
      as.list(as.integer(counts)) |> setNames(categories)
    )
}), fill = TRUE)

saveRDS(sum_table, file.path(PROCESSED_DIR, "sum_table.rds"))


author_table <- sum_table %>% 
              group_by(author) %>%
              summarise(across(where(is.numeric), sum, na.rm = TRUE))

saveRDS(author_table, file.path(PROCESSED_DIR, "author_table.rds"))



genre_table <- sum_table %>% 
              group_by(genre) %>%
              summarise(across(where(is.numeric), sum, na.rm = TRUE))
                
saveRDS(genre_table, file.path(PROCESSED_DIR, "genre_table.rds"))


# perform proportion of category analysis
author_stats <- author_table %>%
                mutate(across(where(is.numeric) & !tokens, ~ (.x / tokens)*100 ))

saveRDS(author_stats, file.path(RESULTS_DIR, "lexicon_stats", "author_stats.rds"))

genre_stats <- genre_table %>%
                mutate(across(where(is.numeric) & !tokens, ~ (.x / tokens)*100 ))

saveRDS(genre_stats, file.path(RESULTS_DIR,"lexicon_stats", "genre_stats.rds"))
                

#create charts

author_long <- author_stats |>
  pivot_longer(
    cols = -c(author, tokens),
    names_to = "category",
    values_to = "value"
  )

author_plot <-  ggplot(author_long, aes(x = value, y = author, fill = category)) +
  geom_bar(position="dodge", stat="identity") 

ggsave(file.path(RESULTS_DIR,"lexicon_stats", "author_plot.png"), plot = author_plot, width = 6, height = 4, units = "in")




genre_long <- genre_stats |>
  pivot_longer(
    cols = -c(genre, tokens),
    names_to = "category",
    values_to = "value"
  )

genre_plot <-  ggplot(genre_long, aes(x = value, y = genre, fill = category)) +
  geom_bar(position="dodge", stat="identity") 

ggsave(file.path(RESULTS_DIR,"lexicon_stats", "genre_plot.png"), plot = genre_plot, width = 6, height = 4, units = "in")
