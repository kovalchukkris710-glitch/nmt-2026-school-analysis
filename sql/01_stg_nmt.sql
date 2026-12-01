-- Purpose: Prepare NMT source data for further processing
-- Source: raw_nmt
-- Output: stg_nmt
-- SQL dialect: GoogleSQL (BigQuery)

CREATE OR REPLACE VIEW
    `your-project-id.school_analytics.stg_nmt` AS

SELECT
    -- Participant attributes
    outid AS participant_id,
    RegTypeName AS participant_type,

    -- Educational institution attributes
    EOedeboid AS school_edbo_id,
    EOName AS institution_name,
    EOTypeName AS institution_type,

    -- Ukrainian language results
    UkrBlockStatus AS ukrainian_status,
    UkrBlockBall100 AS ukrainian_score,

    -- Mathematics results
    MathBlockStatus AS math_status,
    MathBlockBall100 AS math_score,

    -- History of Ukraine results
    HistBlockStatus AS history_status,
    HistBlockBall100 AS history_score

FROM `your-project-id.school_analytics.raw_nmt`;
