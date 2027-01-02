install.packages("e1071")
install.packages("cluster")
install.packages("factoextra")
install.packages("clusterSim")



library(Matrix)
library(irlba)
library(cluster)
library(clusterSim)
library(e1071)
library(factoextra)



#following https://www.geeksforgeeks.org/r-language/fuzzy-clustering-in-r/

source(here::here("R", "config.R"))

passages<- readRDS(file.path(PROCESSED_DIR, "retrieved_passages.rds"))
dtm <- DocumentTermMatrix(VCorpus(VectorSource(passages$passage)),
         control = list(removePunctuation = TRUE, stopwords = TRUE, weighting = weightTfIdf))

log_info(sprintf("Number of words: %s ", dim(dtm)[2]))                                  

X <- sparseMatrix(i = dtm$i, j = dtm$j, x = dtm$v,
                  dims = dim(dtm), dimnames = dimnames(dtm))

d <- 9
s <- irlba(X, nv = d) #find d strongest word patterns
Z <- s$u %*% diag(s$d) #weigh each pattern
Z <- Z / sqrt(rowSums(Z^2)) #avg


#check ideal class no for kmeans
# gap_stat <- clusGap(Z, FUN = kmeans, nstart = 25,
#                     K.max = 10, B = 50)
# print(gap_stat)
# fviz_gap_stat(gap_stat)
#curving stops at 4-7. DB lowest at lower values.



n_cluster <-5
m <- 1.8
result <- cmeans(Z, centers = n_cluster, m = m)

fuzzy_membership_matrix <- result$membership
initial_centers <- result$centers
final_centers <- t(result$centers)
cluster_membership <- as.data.frame(result$membership)
passages <- cbind(passages, cluster_membership)
 

db_index <- index.DB(Z, result$cluster, centrotypes = "centroids")
log_info(sprintf("Davies Bouldin Index: %s",db_index$DB))


saveRDS(passages, file.path(RESULTS_DIR,"cluster_stats", "cmeans.RDS"))