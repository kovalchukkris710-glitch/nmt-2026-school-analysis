-- Purpose: Transform NMT results from wide to long format
-- Source: analysis_nmt_schools
-- Output: analysis_nmt_long
-- Target grain: one participant per subject
-- SQL dialect: GoogleSQL (BigQuery)

CREATE OR REPLACE VIEW
    `your-project-id.school_analytics.analysis_nmt_long` AS

-- Ukrainian language
SELECT
    participant_id,
    school_edbo_id,
    school_name,
    school_type,
    school_status,
    ownership_type,
    region_clean,
    locality,
    'ukrainian' AS subject,
    ukrainian_status AS status,
    ukrainian_score AS score
FROM `your-project-id.school_analytics.analysis_nmt_schools`

UNION ALL

-- Mathematics
SELECT
    participant_id,
    school_edbo_id,
    school_name,
    school_type,
    school_status,
    ownership_type,
    region_clean,
    locality,
    'math' AS subject,
    math_status AS status,
    math_score AS score
FROM `your-project-id.school_analytics.analysis_nmt_schools`

UNION ALL

-- History of Ukraine
SELECT
    participant_id,
    school_edbo_id,
    school_name,
    school_type,
    school_status,
    ownership_type,
    region_clean,
    locality,
    'history' AS subject,
    history_status AS status,
    history_score AS score
FROM `your-project-id.school_analytics.analysis_nmt_schools`;
