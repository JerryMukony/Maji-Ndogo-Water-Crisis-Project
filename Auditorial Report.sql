SELECT
	a.location_id,
	v.source_id,
    a.true_water_source_score AS auditor_score,
    w.subjective_quality_score AS employeee_score,
    (a.true_water_source_score - w.subjective_quality_score) AS score_diff,
    s.type_of_water_source AS survey_source,
    a.type_of_water_source AS auditor_sorce
FROM auditor_report AS a
JOIN visits AS v
	ON a.location_id = v.location_id
JOIN water_quality AS w
	ON v.record_id = w.record_id
JOIN water_source AS s
	ON v.source_id = s.source_id;
-- WHERE a.true_water_source_score != w.subjective_quality_score
-- WHERE (a.true_water_source_score - w.subjective_quality_score) != 0
-- WHERE s.type_of_water_source != a.type_of_water_source

-- Part 2:
WITH Incorrect_records_CTE AS
(
SELECT
	v.location_id AS location_id,
    v.record_id,
    e.employee_name,
    w.subjective_quality_score AS employee_score,
    a.true_water_source_score AS auditor_score
FROM auditor_report AS a
JOIN visits AS v
	ON a.location_id = v.location_id
JOIN water_quality AS w
	ON v.record_id = w.record_id
JOIN water_source AS s
	ON v.source_id = s.source_id
JOIN employee AS e
	ON e.assigned_employee_id = v.assigned_employee_id
WHERE a.true_water_source_score != w.subjective_quality_score
)
SELECT DISTINCT
	employee_name,
    COUNT(employee_name) AS Number_of_Mistakes
FROM Incorrect_records_CTE
GROUP BY employee_name
ORDER BY Number_of_Mistakes desc