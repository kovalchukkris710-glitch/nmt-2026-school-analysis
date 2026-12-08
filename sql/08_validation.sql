-- ============================================================
-- Project: NMT 2026 School Analysis
-- Purpose: Data Quality & Validation
-- SQL dialect: GoogleSQL (BigQuery)
--
-- Replace 'your-project-id' with your Google Cloud project ID.
-- ============================================================


-- ============================================================
-- CHECK 01
-- NMT data completeness before and after cleaning
-- ============================================================

SELECT
    'clean_nmt' AS source,
    COUNT(*) AS cnt_students,

    COUNTIF(school_edbo_id IS NULL) AS cnt_school_id_null,
    COUNTIF(institution_name IS NULL) AS cnt_institution_name_null,
    COUNTIF(institution_type IS NULL) AS cnt_institution_type_null,

    COUNTIF(ukrainian_status IS NULL OR ukrainian_status = 'null')
        AS cnt_uk_status_null,
    COUNTIF(ukrainian_score IS NULL) AS cnt_uk_score_null,

    COUNTIF(math_status IS NULL OR math_status = 'null')
        AS cnt_math_status_null,
    COUNTIF(math_score IS NULL) AS cnt_math_score_null,

    COUNTIF(history_status IS NULL OR history_status = 'null')
        AS cnt_hist_status_null,
    COUNTIF(history_score IS NULL) AS cnt_hist_score_null

FROM `your-project-id.school_analytics.clean_nmt`

UNION ALL

SELECT
    'stg_nmt' AS source,
    COUNT(*) AS cnt_students,

    COUNTIF(school_edbo_id IS NULL OR school_edbo_id = 'null'),
    COUNTIF(institution_name IS NULL OR institution_name = 'null'),
    COUNTIF(institution_type IS NULL OR institution_type = 'null'),

    COUNTIF(ukrainian_status IS NULL OR ukrainian_status = 'null'),
    COUNTIF(ukrainian_score IS NULL OR ukrainian_score = 'null'),

    COUNTIF(math_status IS NULL OR math_status = 'null'),
    COUNTIF(math_score IS NULL OR math_score = 'null'),

    COUNTIF(history_status IS NULL OR history_status = 'null'),
    COUNTIF(history_score IS NULL OR history_score = 'null')

FROM `your-project-id.school_analytics.stg_nmt`;


-- ============================================================
-- CHECK 02
-- NMT score data type validation
-- Expected data type: FLOAT64
-- ============================================================

SELECT
    column_name,
    data_type

FROM `your-project-id.school_analytics.INFORMATION_SCHEMA.COLUMNS`

WHERE table_name = 'clean_nmt'
    AND column_name IN (
        'ukrainian_score',
        'math_score',
        'history_score'
    )

ORDER BY column_name;


-- ============================================================
-- CHECK 03
-- Participant uniqueness after data integration
-- Expected: total rows = unique participants
-- ============================================================

SELECT
    COUNT(*) AS cnt_student,
    COUNT(DISTINCT participant_id) AS cnt_uniq_students

FROM `your-project-id.school_analytics.analysis_nmt_schools`;


-- ============================================================
-- CHECK 04
-- Sample distribution by ownership
-- ============================================================

SELECT
    ownership_type,
    COUNT(participant_id) AS cnt_student,
    COUNT(DISTINCT school_edbo_id) AS cnt_schools

FROM `your-project-id.school_analytics.analysis_nmt_schools`

GROUP BY ownership_type;


-- ============================================================
-- CHECK 05
-- Sample distribution across all ownership and school types
-- ============================================================

SELECT
    ownership_type,
    school_type,
    COUNT(participant_id) AS cnt_students,
    COUNT(DISTINCT school_edbo_id) AS cnt_schools

FROM `your-project-id.school_analytics.analysis_nmt_schools`

GROUP BY
    ownership_type,
    school_type

ORDER BY
    cnt_students,
    cnt_schools;


-- ============================================================
-- CHECK 06
-- Sample distribution by school type and ownership
-- Main analytical population:
-- municipal and private schools
-- ============================================================

SELECT
    ownership_type,
    school_type,

    COUNT(participant_id) AS cnt_students,
    COUNT(DISTINCT school_edbo_id) AS cnt_schools,

    -- Total records within each ownership group
    SUM(COUNT(*)) OVER (
        PARTITION BY ownership_type
    ) AS total_students_by_ownership,

    -- Share of records by school type within ownership group
    ROUND(
        SAFE_DIVIDE(
            COUNT(*),
            SUM(COUNT(*)) OVER (
                PARTITION BY ownership_type
            )
        ) * 100,
        1
    ) AS share_students

FROM `your-project-id.school_analytics.analysis_nmt_schools`

WHERE ownership_type IN (
    'Комунальна',
    'Приватна'
)

GROUP BY
    school_type,
    ownership_type

ORDER BY
    ownership_type,
    cnt_students DESC;


-- ============================================================
-- CHECK 07
-- Score completeness and ranges by subject and result status
-- Expected credited score range: 100-200
-- ============================================================

-- Ukrainian language

SELECT
    'ukrainian' AS subject,
    ukrainian_status AS status,

    COUNT(*) AS cnt_student,
    COUNTIF(ukrainian_score IS NULL) AS cnt_score_null,
    MIN(ukrainian_score) AS min_score,
    MAX(ukrainian_score) AS max_score

FROM `your-project-id.school_analytics.analysis_nmt_schools`

GROUP BY status

UNION ALL

-- Mathematics

SELECT
    'math' AS subject,
    math_status AS status,

    COUNT(*) AS cnt_student,
    COUNTIF(math_score IS NULL) AS cnt_score_null,
    MIN(math_score) AS min_score,
    MAX(math_score) AS max_score

FROM `your-project-id.school_analytics.analysis_nmt_schools`

GROUP BY status

UNION ALL

-- History of Ukraine

SELECT
    'history' AS subject,
    history_status AS status,

    COUNT(*) AS cnt_student,
    COUNTIF(history_score IS NULL) AS cnt_score_null,
    MIN(history_score) AS min_score,
    MAX(history_score) AS max_score

FROM `your-project-id.school_analytics.analysis_nmt_schools`

GROUP BY status

ORDER BY
    subject,
    status;


-- ============================================================
-- CHECK 08
-- Final school-level metrics validation
-- Expected average score range: 100-200
-- Expected failed threshold rate: 0-100%
-- ============================================================

SELECT
    subject,

    -- Number of records with a non-null school identifier
    COUNT(school_edbo_id) AS cnt_school_rows,

    -- Average score range
    MIN(avg_score) AS min_avg_score,
    MAX(avg_score) AS max_avg_score,
    COUNTIF(avg_score IS NULL) AS cnt_avg_score_null,

    -- Failed threshold rate range
    MIN(failed_threshold_rate) AS min_failed_rate,
    MAX(failed_threshold_rate) AS max_failed_rate,
    COUNTIF(failed_threshold_rate IS NULL) AS cnt_failed_rate_null

FROM `your-project-id.school_analytics.school_subject_metrics`

GROUP BY subject

ORDER BY subject;
