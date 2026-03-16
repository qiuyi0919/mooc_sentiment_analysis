library(tidytext)
library(tm)
library(topicmodels)
library(ldatuning)
library(tidyverse)
library(Rmpfr)
library(readr)

preprocessed_reviews <- read_csv("/Users/yuqiuyi/Desktop/final_analysis_0921/preprocessed_v4.csv")

# topic modelling

dtm <- preprocessed_reviews %>%
  count(sentence_id, word) %>%
  cast_dtm(sentence_id, word, n)

# Ensure there are no empty documents in the DTM
row_sums <- rowSums(as.matrix(dtm))
dtm_filtered <- dtm[row_sums > 0, ]

# Check the dimensions of the filtered DTM
print(dim(dtm_filtered))

# Find the optimal number of topics using ldatuning
result <- ldatuning::FindTopicsNumber(
  dtm_filtered,
  topics = seq(from = 2, to = 25, by = 1),
  #metrics = c("Griffiths2004", "CaoJuan2009", "Arun2010", "Deveaud2014"),
  metrics = c("CaoJuan2009", "Arun2010", "Deveaud2014"),
  method = "Gibbs",
  control = list(seed = 1234),
  mc.cores = 1L,
  verbose = TRUE
)



# HERE
# Plot the result to find the optimal number of topics
FindTopicsNumber_plot(result)


# topic numbers: 7, 9, 11

# Define the grid of hyperparameters
alpha_values <- c(0.01, 0.1, 1.0)
beta_values <- c(0.001, 0.01, 0.1)
topic_numbers <- c(9, 11)
best_perplexity <- Inf
best_alpha <- NA
best_beta <- NA

# Function to train and evaluate the model
evaluate_model <- function(dtm, k, alpha, beta) {
  control <- list(alpha = alpha, seed = 1234, delta = beta)
  model <- LDA(dtm, k = k, method = "Gibbs", control = control)
  perplexity(model, dtm)
}

# Perform the grid search
for (k in topic_numbers) {
  for (alpha in alpha_values) {
    for (beta in beta_values) {
      perplexity <- evaluate_model(dtm_filtered, k, alpha, beta)
      cat("K:", k, "Alpha:", alpha, "Beta:", beta, "Perplexity:", perplexity, "\n")
      if (perplexity < best_perplexity) {
        best_perplexity <- perplexity
        best_alpha <- alpha
        best_beta <- beta
        best_k <- k
      }
    }
  }
}

cat("Best Hyperparameters and Number of Topics:\n")
cat("K:", best_k, "Alpha:", best_alpha, "Beta:", best_beta, "Perplexity:", best_perplexity, "\n")


# Train the final model with the best parameters
best_model <- LDA(dtm_filtered, k = best_k, method = "Gibbs", 
                  control = list(alpha = best_alpha, delta = best_beta, 
                                 seed = 1234, estimate.beta = TRUE))

top_terms <- tidy(best_model, matrix = "beta") %>%
  group_by(topic) %>%
  top_n(15, beta) %>%
  ungroup() %>%
  arrange(topic, -beta)

freq_words <-top_terms %>%
  group_by(topic) %>%
  summarise(terms = paste(term, collapse = ", "))

#Output frequent words
write_csv(freq_words, "/Users/yuqiuyi/Desktop/final_analysis_0921/freq_words_v4_0921.csv")

# Predict the topics for each sentence in the filtered DTM
topic_assignments <- posterior(best_model, dtm_filtered)$topics
predicted_topics <- apply(topic_assignments, 1, which.max)

# Create a data frame with sentence IDs and their corresponding predicted topics
topic_df <- data.frame(sentence_id = as.integer(rownames(topic_assignments)), Topic = predicted_topics)

# Merge the predicted topics with the original preprocessed_reviews

final_reviews <- preprocessed_reviews %>% 
  group_by(sentence_id) %>% 
  summarize(word = paste(word, collapse = " ")) %>% 
  left_join(topic_df, by = "sentence_id")
  

sentences_for_SA <- read_csv("/Users/yuqiuyi/Desktop/final_analysis_0921/sentences_for_SA_v4.csv") %>% 
  filter(course_name != "PhS_course_8")

sentences_for_SA <- left_join(sentences_for_SA, final_reviews, by = "sentence_id")



write_csv(sentences_for_SA, "/Users/yuqiuyi/Desktop/final_analysis_0921/sentences_for_SA_topics_v4.csv")


# get an alternative model
# Train the final model with the best parameters
alternative_model <- LDA(dtm_filtered, k = 9, method = "Gibbs", 
                  control = list(alpha = 0.1, delta = 0.01, 
                                 seed = 1234, estimate.beta = TRUE))

top_terms_9 <- tidy(alternative_model, matrix = "beta") %>%
  group_by(topic) %>%
  top_n(15, beta) %>%
  ungroup() %>%
  arrange(topic, -beta)

freq_words_9 <-top_terms_9 %>%
  group_by(topic) %>%
  summarise(terms = paste(term, collapse = ", "))

#Output frequent words
write_csv(freq_words_9, "/Users/yuqiuyi/Desktop/final_analysis_0921/freq_words_9_v3_0921.csv")

# Predict the topics for each sentence in the filtered DTM
topic_assignments_9 <- posterior(alternative_model, dtm_filtered)$topics
predicted_topics_9 <- apply(topic_assignments_9, 1, which.max)

# Create a data frame with sentence IDs and their corresponding predicted topics
topic_df_9 <- data.frame(sentence_id = as.integer(rownames(topic_assignments_9)), Topic = predicted_topics_9)

# Merge the predicted topics with the original preprocessed_reviews

final_reviews_9 <- preprocessed_reviews %>% 
  group_by(sentence_id) %>% 
  summarize(word = paste(word, collapse = " ")) %>% 
  left_join(topic_df_9, by = "sentence_id")


sentences_for_SA_9 <- read_csv("/Users/yuqiuyi/Desktop/final_analysis_0921/sentences_for_SA.csv") %>% 
  filter(course_name != "PhS_course_8")

sentences_for_SA_9 <- left_join(sentences_for_SA_9, final_reviews_9, by = "sentence_id")



write_csv(sentences_for_SA_9, "/Users/yuqiuyi/Desktop/final_analysis_0921/sentences_for_SA_topics_9_v3.csv")
