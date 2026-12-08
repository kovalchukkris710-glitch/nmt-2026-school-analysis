-- Purpose: Prepare EDEBO school registry data
-- Source: raw_schools
-- Output: stg_schools
-- SQL dialect: GoogleSQL (BigQuery)

CREATE OR REPLACE VIEW
    `your-project-id.school_analytics.stg_schools` AS

SELECT
    -- School identification
    `Назва закладу освіти` AS school_name,
    `Код в ЄДЕБО` AS school_edbo_id,

    -- School attributes
    `Статус` AS school_status,
    `Тип закладу` AS school_type,
    `Форма власності` AS ownership_type,

    -- Geographic attributes
    `Регіон` AS region,
    `Населений пункт` AS locality

FROM `your-project-id.school_analytics.raw_schools`;
