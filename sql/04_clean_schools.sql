-- Purpose: Clean and standardize school registry data
-- Source: stg_schools
-- Output: clean_schools
-- SQL dialect: GoogleSQL (BigQuery)

CREATE OR REPLACE VIEW
    `your-project-id.school_analytics.clean_schools` AS

SELECT
    school_name,

    -- Standardize school identifier for integration with NMT
    CAST(school_edbo_id AS STRING) AS school_edbo_id,

    school_status,
    school_type,
    ownership_type,
    region,

    -- Extract region from locality when region is missing
    IF(
        region IS NOT NULL,
        region,
        TRIM(
            REGEXP_EXTRACT(
                locality,
                r'([^,]+ область)'
            )
        )
    ) AS region_clean,

    locality

FROM `your-project-id.school_analytics.stg_schools`;
