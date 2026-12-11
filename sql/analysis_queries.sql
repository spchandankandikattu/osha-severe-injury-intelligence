-- OSHA severe injury reports - analysis queries
-- table: injuries (output of notebook 01)
-- written for SQLite, but they also run on PostgreSQL / MySQL 8 with minor changes

-- name: yearly_trend
WITH y AS (
    SELECT year, COUNT(*) AS reports, SUM(amputation_flag) AS amputations
    FROM injuries
    GROUP BY year
)
SELECT year,
       reports,
       amputations,
       ROUND(100.0 * amputations / reports, 1) AS amputation_pct,
       reports - LAG(reports) OVER (ORDER BY year) AS change_vs_prev_year,
       ROUND(100.0 * (reports - LAG(reports) OVER (ORDER BY year)) / LAG(reports) OVER (ORDER BY year), 1) AS yoy_pct
FROM y
ORDER BY year;

-- name: sector_amputation_rate
SELECT sector,
       COUNT(*) AS reports,
       SUM(amputation_flag) AS amputations,
       ROUND(100.0 * AVG(amputation_flag), 1) AS amputation_pct,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM injuries), 1) AS share_of_all_reports
FROM injuries
GROUP BY sector
HAVING COUNT(*) >= 100
ORDER BY reports DESC;

-- name: state_rank
SELECT state,
       COUNT(*) AS reports,
       SUM(amputation_flag) AS amputations,
       RANK() OVER (ORDER BY COUNT(*) DESC) AS rank_by_reports
FROM injuries
GROUP BY state
ORDER BY rank_by_reports
LIMIT 15;

-- name: repeat_employers
SELECT employer,
       COUNT(*) AS reports,
       COUNT(DISTINCT state) AS states,
       SUM(amputation_flag) AS amputations,
       MIN(year) AS first_year,
       MAX(year) AS last_year
FROM injuries
WHERE employer NOT IN ('', 'NAN')
GROUP BY employer
HAVING COUNT(*) >= 5
ORDER BY reports DESC
LIMIT 20;

-- name: event_source_combos
SELECT event_div,
       source_div,
       COUNT(*) AS reports,
       ROUND(100.0 * AVG(amputation_flag), 1) AS amputation_pct
FROM injuries
GROUP BY event_div, source_div
ORDER BY reports DESC
LIMIT 15;

-- name: body_part_outcomes
SELECT part_of_body_title,
       COUNT(*) AS reports,
       SUM(CASE WHEN outcome = 'Amputation' THEN 1 ELSE 0 END) AS amputations,
       SUM(CASE WHEN outcome = 'Hospitalization only' THEN 1 ELSE 0 END) AS hospital_only,
       ROUND(100.0 * AVG(amputation_flag), 1) AS amputation_pct
FROM injuries
GROUP BY part_of_body_title
ORDER BY reports DESC
LIMIT 12;

-- name: inspection_rate
SELECT outcome,
       COUNT(*) AS reports,
       ROUND(100.0 * AVG(inspected), 1) AS inspected_pct
FROM injuries
GROUP BY outcome
ORDER BY reports DESC;

-- name: top_sector_per_state
WITH c AS (
    SELECT state, sector, COUNT(*) AS reports,
           ROW_NUMBER() OVER (PARTITION BY state ORDER BY COUNT(*) DESC) AS rn
    FROM injuries
    GROUP BY state, sector
)
SELECT state, sector AS top_sector, reports
FROM c
WHERE rn = 1
ORDER BY reports DESC;
