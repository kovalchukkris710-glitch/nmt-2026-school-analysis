-- Purpose: Aggregate NMT 2026 results by school and subject
-- Source: analysis_nmt_long
-- Output: school_subject_metrics
-- Target grain: one school per subject
-- SQL dialect: GoogleSQL (BigQuery)

CREATE OR REPLACE VIEW
  `your-project-id.school_analytics.school_subject_metrics` AS

WITH school_metrics AS (
    SELECT
        school_edbo_id,
        school_name,
        school_type,
        ownership_type,
        region_clean,
        locality,
        school_status,
        subject,

        -- Total number of records
        COUNT(*) AS cnt_students,

        -- Credited and failed results
        COUNTIF(status = 'Зараховано') AS credited_students,
        COUNTIF(status = 'Не подолав поріг') AS failed_students,

        -- Average score for credited results only
        AVG(
            CASE
                WHEN status = 'Зараховано' THEN score
            END
        ) AS avg_score

    FROM `your-project-id.school_analytics.analysis_nmt_long`

    GROUP BY
        school_edbo_id,
        school_name,
        school_type,
        ownership_type,
        region_clean,
        subject,
        locality,
        school_status
)

SELECT
    *,
  
    -- Percentage of participants who failed the threshold.
    -- Absent and cancelled results are excluded.
    -- SAFE_DIVIDE returns NULL when the denominator is zero.

    ROUND(
        SAFE_DIVIDE(
            failed_students,
            credited_students + failed_students
        ) * 100,
        1
    ) AS failed_threshold_rate

FROM school_metrics;
