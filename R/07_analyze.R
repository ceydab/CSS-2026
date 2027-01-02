

cmeans<- readRDS(file.path(RESULTS_DIR, "cluster_stats", "cmeans.rds"))
table(result$cluster) 


summary(apply(result$membership, 1, max)) 

top <- apply(result$membership, 1, max)
table(top < 0.5)                              # number of ambiguous documents

for (j in 1:5) {
  cat("\n--- Cluster", j, "---\n")
  best <- order(result$membership[, j], decreasing = TRUE)[1:5]
  print(substr(passages$passage[best], 1, 200))    # most typical passages
}

label <- ifelse(top < 0.5, "mixed", as.character(result$cluster))

table(label)
