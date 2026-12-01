-- Purpose: Create analytical dataset for 2026 school graduates
-- Sources: clean_nmt, clean_schools
-- Output: analysis_nmt_schools
-- Target grain: one participant
-- SQL dialect: GoogleSQL (BigQuery)

CREATE OR REPLACE VIEW
    `your-project-id.school_analytics.analysis_nmt_schools` AS

SELECT
    -- Participant identifier
    nmt.participant_id,

    -- School attributes
    nmt.school_edbo_id,
    schools.school_name,
    schools.school_type,
    schools.school_status,
    schools.ownership_type,
    schools.region_clean,
    schools.locality,

    -- Ukrainian language results
    nmt.ukrainian_status,
    nmt.ukrainian_score,

    -- Mathematics results
    nmt.math_status,
    nmt.math_score,

    -- History of Ukraine results
    nmt.history_status,
    nmt.history_score

FROM `your-project-id.school_analytics.clean_nmt` AS nmt

-- Match NMT participants with the EDEBO school registry
INNER JOIN `your-project-id.school_analytics.clean_schools` AS schools
    ON nmt.school_edbo_id = schools.school_edbo_id

-- Include only 2026 school graduates
WHERE nmt.participant_type =
    'Випускник загальноосвітнього навчального закладу 2026 року';
