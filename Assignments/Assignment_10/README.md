# BIOL 3100 Final Project: What predicts county diabetes rates in the US?

Kynan Sigua · BIOL 3100

**Question:** Which county-level factors best explain differences in adult diabetes rates across
the United States, and how do Utah counties compare?

## Data

**CDC PLACES: Local Data for Better Health, County Data, 2025 release** (data.gov).
Model-based estimates built from the Behavioral Risk Factor Surveillance System (BRFSS)
and Census population data. 3,143 counties. Public, free, no personal information.

## Files

```
Final_Project/
├── Final_Project.Rproj            # open this first so relative paths work
├── places_county_2025.csv         # raw data, never edited
├── 01_clean_data.R                # cleans the raw data
├── cleaned_places.csv             # output of 01_clean_data.R
├── BIOL3100_final_report.Rmd      # report source
├── BIOL3100_final_report.html     # knitted report for GitHub site
└── README.md
```

## How to run

1. Open `Final_Project.Rproj` in RStudio.
2. Open `01_clean_data.R` and click **Source**. This makes `cleaned_places.csv`.
3. Open `BIOL3100_final_report.Rmd` and click **Knit**.

Packages: `tidyverse`, `janitor`, `skimr`, `easystats`, `patchwork`.

## Cleaned data: `cleaned_places.csv`

One row per county, 24 columns.

| Column(s) | Meaning |
|---|---|
| `state`, `county`, `fips` | County identifiers |
| `adult_pop` | Adults 18+ |
| `lon`, `lat` | County center, for the map |
| `<measure>_crude` | Crude prevalence (%): actual percentage of adults |
| `<measure>_adj` | Age-adjusted prevalence (%): fair comparison across counties (used in the report) |
| `utah` | TRUE for Utah's 29 counties |
| `has_core` | TRUE if all measures are present (FALSE for KY and PA) |
| `small_county` | TRUE if fewer than 1,000 adults (rates are unstable) |
| `diabetes_adults` | Estimated number of adults with diabetes |

Measures: `diabetes` (outcome), `obesity`, `inactivity` (no leisure-time physical activity),
`high_bp`, `smoking`, `uninsured`, `checkup`.

## Cleaning decisions

- Cleaned column names with `janitor::clean_names()` and kept 7 of 40 PLACES measures.
- Adult population converted from text ("1,185,813") to numbers.
- Longitude and latitude separated out of the `Geolocation` column for the map.
- Kentucky (120) and Pennsylvania (67) counties are missing most measures in this release.
  They stay in the file but are flagged `has_core = FALSE` and left out of the analysis.
- Counties with fewer than 1,000 adults (51) are left out of the analysis because their rates are unstable.

## The report

- Uses **age-adjusted** rates so counties with different age structures compare fairly.
- Methods: `correlation()`, `lm()` models compared with `compare_performance()`, `parameters()`,
  residual checks, and a t-test for Utah vs the rest of the US.
- Sections: question → data → distributions → crude vs age-adjusted → correlations →
  multiple regression → assumption checks → Utah vs rest of US → residual map → conclusions.
- Interpretation paragraphs are drafts marked `<!-- ✏️ DRAFT -->`: edit them into your own words.

## Caveats

- PLACES values are modeled estimates, not direct counts, and the model uses age, sex, race and
  poverty, so measures are partly correlated by design.
- Results describe counties, not individuals, and show association, not causation.
