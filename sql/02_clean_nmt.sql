-- Purpose: Clean and standardize NMT source data
-- Source: stg_nmt
-- Output: clean_nmt
-- SQL dialect: GoogleSQL (BigQuery)

CREATE OR REPLACE VIEW
    `your-project-id.school_analytics.clean_nmt` AS

SELECT
    participant_id,
    participant_type,

    -- Convert textual 'null' values to SQL NULL
    NULLIF(school_edbo_id, 'null') AS school_edbo_id,
    NULLIF(institution_name, 'null') AS institution_name,
    NULLIF(institution_type, 'null') AS institution_type,

    -- Ukrainian language results
    ukrainian_status,
    SAFE_CAST(
        REPLACE(ukrainian_score, ',', '.') AS FLOAT64
    ) AS ukrainian_score,

    -- Mathematics results
    math_status,
    SAFE_CAST(
        REPLACE(math_score, ',', '.') AS FLOAT64
    ) AS math_score,

    -- History of Ukraine results
    history_status,
    SAFE_CAST(
        REPLACE(history_score, ',', '.') AS FLOAT64
    ) AS history_score

FROM `your-project-id.school_analytics.stg_nmt`;
