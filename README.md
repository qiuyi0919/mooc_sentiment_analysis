# MOOC Sentiment Analysis

This project analyzes large-scale learner reviews from Coursera to understand how course content and instructional style relate to learner satisfaction. Using web scraping, natural language processing, topic modeling, and statistical analysis, the project quantifies sentiment at both the course and thematic level and identifies linguistic features associated with lower satisfaction.

## Project Overview

* Collected **20,000+ learner reviews** from MOOC platforms via web scraping.
* Performed **sentiment analysis** to measure learner satisfaction across courses and themes.
* Applied **topic modeling (LDA)** to uncover common discussion themes in reviews.
* Conducted **correlation and regression analysis** to examine how language use relates to sentiment.
* Found that **command-heavy instructional language** is significantly negatively associated with learner satisfaction (*p* < 0.05).

## Data Collection

* Reviews were scraped using **BeautifulSoup**.
* Raw HTML pages were parsed and cleaned to extract review text and metadata.
* Preprocessing steps included tokenization, stop-word removal, and text normalization.

## Methods

### Sentiment Analysis

* Applied lexicon-based and/or model-based sentiment analysis to assign polarity scores to reviews.
* Aggregated sentiment scores at the **course level** and **topic level** to compare learner satisfaction patterns.

### Topic Modeling

* Used **Latent Dirichlet Allocation (LDA)** to classify reviews into **7 latent themes**.
* Topics capture recurring themes such as instructional style, workload, clarity, and engagement.

### Statistical Analysis

* Conducted **correlation analysis** between linguistic features and sentiment scores.
* Ran **regression models in R** to test the relationship between topic prevalence, command-style language, and learner satisfaction.
* Results indicate that higher usage of directive or command-heavy speech is associated with lower satisfaction (*p* < 0.05).

## Tools & Technologies

* **Python**

  * BeautifulSoup (web scraping)
* **R**
  
  * NLP preprocessing and topic modeling
  * Correlation analysis
  * Regression modeling
* **LDA** for topic modeling
* Standard data science libraries for analysis and visualization

## Key Findings

* Learner sentiment varies substantially across thematic dimensions.
* Instructional tone matters: courses with more command-heavy language tend to receive lower satisfaction scores.
* Topic modeling provides interpretable insights into how learners discuss course quality beyond simple star ratings.


## Author

Qiuyi Yu


* Add **badges**, **figures**, or **example outputs**
* Align it tightly with a **BCG X / DS intern resume bullet**
