# Power BI Dashboard

File: `OSHA_Severe_Injury_Dashboard.pbix` (this folder)

## Data model

Tables come from notebook 01 (`data/processed/powerbi/`) and notebook 03 (`risk_profiles.csv`).

| Table | Key | Joins to |
|---|---|---|
| fact_injury | id | - |
| dim_event | event | fact_injury[event] (1 to many) |
| dim_source | source | fact_injury[source] (1 to many) |
| dim_body_part | part_of_body | fact_injury[part_of_body] (1 to many) |
| dim_nature | nature | fact_injury[nature] (1 to many) |
| narratives | id | fact_injury[id] (1 to 1) |
| Date | Date | fact_injury[eventdate] (1 to many) |
| risk_profiles | - | standalone table for the risk page |

Note: `fact_injury` also has `event_div`, `source_div` and `body_div`. In Power BI I hide those and use the ones
from the dim tables so filters flow through the relationships.

## Date table

```DAX
Date =
ADDCOLUMNS (
    CALENDAR ( MIN ( fact_injury[eventdate] ), MAX ( fact_injury[eventdate] ) ),
    "Year", YEAR ( [Date] ),
    "Month No", MONTH ( [Date] ),
    "Month", FORMAT ( [Date], "MMM" ),
    "Quarter", "Q" & QUARTER ( [Date] ),
    "Year-Month", FORMAT ( [Date], "YYYY-MM" )
)
```
Mark it as a date table, and sort `Month` by `Month No`.

## Measures

```DAX
Total Reports = COUNTROWS ( fact_injury )

Amputations = SUM ( fact_injury[amputation_flag] )

Hospitalizations = SUM ( fact_injury[hospitalized_flag] )

Eye Losses = SUM ( fact_injury[eye_loss_flag] )

Amputation % = DIVIDE ( [Amputations], [Total Reports] )

Inspection Rate = AVERAGE ( fact_injury[inspected] )

Reports PY = CALCULATE ( [Total Reports], SAMEPERIODLASTYEAR ( 'Date'[Date] ) )

Reports YoY % = DIVIDE ( [Total Reports] - [Reports PY], [Reports PY] )

Employers Reporting = DISTINCTCOUNT ( fact_injury[employer] )

Repeat Employers (5+) =
COUNTROWS (
    FILTER ( VALUES ( fact_injury[employer] ), CALCULATE ( [Total Reports] ) >= 5 )
)

Share of All Reports = DIVIDE ( [Total Reports], CALCULATE ( [Total Reports], ALL ( fact_injury ) ) )

Sector Rank =
RANKX ( ALL ( fact_injury[sector] ), [Total Reports], , DESC, DENSE )
```

## Pages

1. **Overview** - KPI cards (Total Reports, Amputations, Amputation %, Hospitalizations, Inspection Rate),
   line chart by Year-Month, filled map by state, slicers for year, sector and outcome.
2. **Industry & Risk** - bar chart of reports by sector, Amputation % by sector, matrix of event_div x source_div
   with conditional formatting, table from `risk_profiles` (predicted vs actual amputation rate).
3. **Injury Details** - decomposition tree (Total Reports -> event_div -> source_div -> body part), donut of outcome,
   top 10 sources.
4. **Employer Drill-down** - table of employers with Total Reports, Amputations, Repeat flag; drill-through page
   showing the narratives for the selected employer.

## Screenshots

Saved in `screenshots/` and used in the main README.
