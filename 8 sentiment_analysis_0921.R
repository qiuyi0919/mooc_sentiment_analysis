library(tidyverse)
library(sentimentr)
library(readr)

# load data
sentences = read_csv("/Users/yuqiuyi/Desktop/reviews_0728/sentences_for_SA_2.csv")

# replace_emoji, replace_emoticon, replace_grade, replace_internet_slang, replace_rating
sentences <- sentences %>% 
  mutate(cleaned_sentence = replace_emoji(sentence)) %>% 
  mutate(cleaned_sentence = replace_emoticon(cleaned_sentence)) %>% 
  mutate(cleaned_sentence = replace_internet_slang(cleaned_sentence)) %>% 
  mutate(cleaned_sentence = replace_rating(cleaned_sentence))

# get sentiment scores
sentiment_scores <- sentiment_by(sentences$cleaned_sentence)
sentences_with_sentiment <- sentences %>%
  mutate(
    sentiment_score = sentiment_scores$ave_sentiment,
    word_count = sentiment_scores$word_count,
    sd_sentiment = sentiment_scores$sd_sentiment
  )

write_csv(sentences_with_sentiment, "/Users/yuqiuyi/Desktop/reviews_0728/SA_result_0806.csv")
sentences = read_csv("/Users/yuqiuyi/Desktop/reviews_0728/SA_result_0806.csv")

SA_topics <- sentences_with_sentiment %>% 
  group_by(topic_name) %>% 
  summarise(sentiment_score = mean(sentiment_score))

SA_summarize_subject <- sentences_with_sentiment %>% 
  group_by(subject) %>% 
  summarise(sentiment_score = mean(sentiment_score))