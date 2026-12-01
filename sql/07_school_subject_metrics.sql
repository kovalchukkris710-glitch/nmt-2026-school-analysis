-- Create aggregation by school + subject
CREATE OR REPLACE VIEW `ukrainian-school-510708.school_analytics.school_subject_metrics` AS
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
    COUNT(*) AS cnt_students,
    COUNTIF(status = 'Зараховано') AS credited_students,
    COUNTIF(status = 'Не подолав поріг') AS failed_students,
    AVG(CASE WHEN status = 'Зараховано' THEN score END) AS avg_score
  FROM `ukrainian-school-510708.school_analytics.analysis_nmt_long`
  GROUP BY school_edbo_id, school_name, school_type, ownership_type, region_clean, subject, locality, school_status
)

SELECT *,
    ROUND(
    SAFE_DIVIDE(
      failed_students,
      credited_students + failed_students
    ) * 100,
    1
  ) AS failed_threshold_rate
FROM school_metrics;
