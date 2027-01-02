# CSS-2026
# The Representation of Animals and Proto-Vegan Ideas in Ancient Greek Literature


## Short summary

This research focuses on Diorisis to analyze how animals were represented and the occur-
rence of proto-vegan ideas in the corpus of Diorisis. To achieve this goal, we create a lexicon of animals,
and scan the corpus to find any relevant texts and evaluate based on author, genre, and category of the
words. We expect to see some occurrences of abstention, yet the non-abstention to dominate the corpus

## Research question
How are animals and proto-vegan ideas represented in Diorisis as a part of ancient Greek Literature?

## Data sources

Diorisis by Alan Turing Institute [https://figshare.com/articles/dataset/The_Diorisis_Ancient_Greek_Corpus/6187256/1]

## Methods
We created a lexicon using llama-krikri-8b-instruct model. We have then used this lexicon to retrieve the connected passages and statistical information about how animals are mentioned in the diorisis.

## Repository structure

```text
CSS-2026/
├── README.md                   
│
├── data/
│   ├── raw/                     
│   └── processed/               # token table, retrieved passages table
│
├── lexicon/
│   ├── seeds.csv                # hand-picked lemmas + group
│   ├── llm_candidates.csv       # llm suggestions to analyze
│   └── lexicon.csv              # final reviewed lexicon (lemma, group,meaning)
│
├── R/
│   ├── config.R
│   ├── utils.R
│   ├── 00_download.R
│   ├── 01_preprocess.R
│   ├── 02_build_lexicon.R
│   ├── 03_lex_stats.R
│   ├── 04_retrieve_passages.R
│   ├── 05_cluster.R           
│   ├── 06_topic_modelling.R
│   └── 07_analyze.R
│
├── results/                     # tables and figures
└── report/
    └── report.qmd
```
## How to run

Run the project in the order of script files from the root. Note: some of the code has small modifications that are explained in the script comments. These modifications are done for the ones who would like to test the code to make sure it runs without issues but does not want to wait for all of it to run. To replicate the results please follow the instructions in the script codes.

## Results


## Limitations
- Time and computational limitations were effective in lexicon creation. We scanned only some part of the texts with LLM to build the lexicon.

- After LLM lexicon extraction, another step could be added. This step would check log likelihood and neighbors to enrich/test the lexicon.

- Instead of clustering the passages, a classification algorithm could be used, if there was enough time for manual labeling of some passages for the model to be trained on.


## AI use

AI assisted coding with Claude Sonnet 5.5

## Licence and citation

MIT Licence
