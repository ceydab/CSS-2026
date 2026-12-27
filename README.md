# CSS-2026
The Representation of Animals and Proto-Vegan Ideas in Ancient Greek Literature
Phase 0: Set up the data

Store the corpus in a table with one row per passage (sentence or short chunk), with columns for author, work, genre, date, passage reference, Greek text and English translation.
Make sure Greek and English are aligned at the passage level, since everything later depends on this.
Normalize the Greek (Unicode NFC, consistent breathings and accents, strip editorial markers).
Record which texts are verse and which are prose, and whether each is a direct author voice or a character speech (you’ll need that later).

Phase 1: Preprocess

Tokenize and lemmatize the Greek with Stanza, CLTK or Dithrax, and add POS and morphology.
Optionally run a dependency parse (Stanza or Trankit trained on the Ancient Greek treebanks) to get subject-verb-object relations.
Lemmatize and tokenize the English translation with spaCy.
Spot-check lemmatizer accuracy on about 100 sentences and record the error rate. Report it in the paper.

Phase 2: Build the lexicon
LSJ and Claude.
Start with seed lemmas in four groups: animals, flesh and eating, sacrifice and killing, and abstention and soul kinship (the list from earlier).
Expand it with PMI or log-likelihood collocations around the seeds and with embeddings (fastText on your lemmatized text).
Review candidates manually and keep only valid ones.
Flag polysemous lemmas (ζῷον, θηρίον, ὄψον) and disambiguate them by context during annotation, not with a blanket rule.

Phase 3: Retrieve passages

Tag every passage containing a seed lemma as an animal passage.
Tag a subset as candidate abstention passages using the abstention, soul-kinship and justice lemmas, plus topic-style search over the English (keyword and embedding similarity to a few example passages).
Keep both sets, because the first is your baseline and the second is your target.

Phase 4: Describe how animals are represented

Compute normalized frequencies of animal lemmas per author, genre and period (per 10,000 tokens).
Use keyness (log-likelihood) to see which animal and flesh terms characterize each genre or author compared to the rest.
Run a syntactic analysis: which verbs take animals as objects (kill, sacrifice, feed, tame, honor) and as subjects (suffer, speak, reason, feel).
Separate literal from figurative use, for example simile versus narrative, with a simple rule or a small classifier.

Phase 5: Manual annotation

Draw a stratified sample, for example 300-500 passages, across genres and periods, oversampling the rare abstention passages.
Define a codebook with categories such as animal as food, sacrificial victim, laborer, kin, moral patient, pollution risk, and metaphor, plus a stance label for abstention passages (endorses, criticizes, mocks, neutral report, absent).
Add a “speaker” field: author, character, or reported doctrine.
Have a second annotator code about 20-30% and compute inter-annotator agreement (Cohen’s kappa). Revise the codebook if agreement is low.

Phase 6: Scale up with models

Train a supervised classifier on your annotations, or prompt an LLM on the English translations, and evaluate it against your human labels (precision, recall, F1) on a held-out set.
Apply it to the full set only if performance is acceptable, and report the accuracy next to the results.
Use the Greek lemma-level signals as a check on what the model infers from English.

Phase 7: Analyze and interpret

Compare category distributions and stance across genres, authors and periods, with confidence intervals or significance tests.
Build collocation or co-occurrence networks showing which concepts cluster around abstention (soul, justice, purity, Golden Age).
Do close readings of a small number of key passages to interpret the quantitative patterns.
Keep “absent” and “neutral” separate from “rejects,” since silence isn’t opposition.

Phase 8: Validate and report

Document the full pipeline for reproducibility (code, versions, lexicon, codebook).
Report limitations: lemmatizer error rate, translation effects, small abstention subsample, and genre confounds.

Two cautions about your data

Because the translations were produced by Claude, if you also use Claude to classify them, errors or smoothing choices in the translation could correlate with the classifier’s reading. Keep the Greek lemma analysis as an independent check, and ideally use a different model or human annotation to validate the labels.
Spot-check key terms across the translation, for example whether ἱερεῖον, σφάζω and θύω are rendered consistently, since inconsistent rendering would distort English-based counts.
