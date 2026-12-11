# Workplace Severe Injury Intelligence (OSHA)

Analysis of U.S. OSHA Severe Injury Reports using SQL, machine learning, deep learning (NLP) and LLM prompt
engineering, with a Power BI dashboard on top.

Capstone project, PG Program in Data Science & Analytics with GenAI (Imarticus Learning).

## Background

Since 2015, employers under federal OSHA have had to report every work-related amputation, in-patient
hospitalization or loss of an eye within 24 hours. That gives a public dataset of tens of thousands of serious
injuries, each with an industry code, location, coded injury details and a free-text description of what happened.

I wanted to answer three practical questions with it:

1. **Where and how do the most serious injuries happen?** (industry, state, event type, object involved)
2. **Which kinds of incidents are most likely to end in an amputation?** so prevention can be prioritised
3. **Can the manual coding of injury narratives be automated?** first with a trained model, then with an LLM

## Data

| | |
|---|---|
| Source | OSHA Severe Injury Reports - https://www.osha.gov/severeinjury |
| Grain | one row per injured worker |
| Main fields | event date, employer, state, NAICS industry code, hospitalized / amputation / loss of eye flags, OIICS codes for nature, body part, event and source, final narrative |

The raw file is not in the repo (size). See [`data/README.md`](data/README.md) to download it.
A 500-row sample of the cleaned data is in `data/sample/`.

## Project structure

```
├── notebooks/
│   ├── 01_data_cleaning_and_eda.ipynb          cleaning, OIICS code grouping, EDA, Power BI tables
│   ├── 02_sql_analysis.ipynb                   SQL analysis (CTEs, window functions) on SQLite
│   ├── 03_amputation_risk_model.ipynb          ML: amputation risk model, 4 algorithms compared
│   ├── 04_narrative_classifier_deep_learning.ipynb   NLP: TF-IDF baseline vs Keras models
│   └── 05_llm_prompt_engineering.ipynb         GenAI: Gemini, 3 prompt versions, extraction, safety brief
├── sql/analysis_queries.sql
├── powerbi/                                    dashboard, DAX measures, data model notes
├── data/                                       raw (not committed), processed, sample
├── reports/figures/                            charts saved by the notebooks
└── models/                                     saved models (created when notebooks run)
```

## Approach

**1. Cleaning and EDA** - standardised column names, parsed dates, removed duplicate report IDs, turned the outcome
columns into flags, mapped NAICS codes to industry sectors and grouped the OIICS codes (event, source, body part)
by their first digit (the OIICS division) so thousands of detailed codes become readable groups.

**2. SQL** - year-over-year trend with `LAG()`, state ranking with `RANK()`, top industry per state with
`ROW_NUMBER()`, repeat employers, amputation rates by industry and by event/source combination.

**3. Amputation risk model** - binary classification (amputation vs not) from industry, event type, source,
body area, state and month. Logistic Regression, Decision Tree, Random Forest and Gradient Boosting compared on
ROC-AUC, PR-AUC, precision, recall and F1, with 5-fold CV. The `nature` column is excluded because it contains the
answer ("Amputations"). The decision threshold is tuned for at least 80% recall, since missing a high-risk case
costs more than a false alarm.

**4. Narrative classifier** - predicts the OIICS event type from the narrative text. TF-IDF + Logistic Regression
baseline vs two Keras models (embedding + average pooling, and a 1D CNN), with class weights and early stopping.

**5. LLM + prompt engineering** - Gemini classifies the same held-out narratives with three prompt versions
(zero-shot -> definitions and rules -> few-shot with JSON output). Scored on the same test set as the trained
models. The JSON version also extracts equipment, task and body part. Last part generates a short safety
brief for an industry, where the prompt only gets real statistics and a check flags any number that is not in
the data.

## Results

<!-- After running the notebooks, paste the tables here:
     - summary table printed at the end of notebook 01
     - reports/ml_results.csv (notebook 03)
     - reports/dl_results.csv + reports/prompt_results.csv (notebooks 04 and 05) -->

### Key numbers

### Amputation risk model

### Narrative classification: trained models vs LLM prompts

## Dashboard

![Dashboard overview](powerbi/screenshots/overview.png)

Four pages: Overview, Industry & Risk, Injury Details, Employer Drill-down.
Data model and DAX measures are documented in [`powerbi/README.md`](powerbi/README.md).

## How to run

Google Colab (what I used):

```python
!git clone https://github.com/spchandankandikattu/osha-severe-injury-intelligence.git
%cd osha-severe-injury-intelligence
!pip install -q -r requirements.txt
```

Upload the OSHA CSV into `data/raw/`, then run the notebooks in order (01 -> 05).
Notebook 05 needs a free Gemini API key saved in Colab Secrets as `GEMINI_API_KEY`.

## Limitations

- Only covers states under federal OSHA. States with their own OSHA plans (e.g. California, Washington) are
  mostly missing, so state counts are not a fair comparison of how safe a state is.
- There is no "number of workers" in the data, so I can compare shares and mixes, not true injury rates.
- Narratives are written by employers and vary a lot in detail.
- The LLM comparison uses a 150-report sample, so its scores have a wider margin of error than the trained models.

## Tools

Python (pandas, scikit-learn, TensorFlow/Keras, matplotlib, seaborn), SQL (SQLite), Google Gemini API, Power BI

## Author

**S P Chandan Kandikattu** - [LinkedIn](https://www.linkedin.com/in/<your-profile>)
