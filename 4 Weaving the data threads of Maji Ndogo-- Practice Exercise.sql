WITH province_totals AS ( -- This CTE calculates the population of each province
	SELECT
		province_name,
        SUM(number_of_people_served) AS total_people_served
	FROM combined_analytics_table
	GROUP BY 
		province_name
	)
SELECT
	ct.province_name,
    ROUND((SUM(CASE WHEN type_of_water_source = 'river' 
		THEN total_people_served ELSE 0 END) * 100.0 /pt.total_people_served), 0) AS river,
	ROUND((SUM(CASE WHEN type_of_water_source = 'shared_tap' 
		THEN total_people_served ELSE 0 END) * 100.0 /pt.total_people_served), 0) AS shared_tap,
	ROUND((SUM(CASE WHEN type_of_water_source = 'tap_in_home' 
		THEN total_people_served ELSE 0 END) * 100.0 /pt.total_people_served), 0) AS tap_in_home,
    ROUND((SUM(CASE WHEN type_of_water_source = 'tap_in_home_broken' 
		THEN total_people_served ELSE 0 END) * 100.0 /pt.total_people_served), 0) AS tap_in_home_broken,
     ROUND((SUM(CASE WHEN type_of_water_source = 'well' 
		THEN total_people_served ELSE 0 END) * 100.0 /pt.total_people_served), 0) AS well  
FROM 
	md_water_services.combined_analytics_table AS ct
JOIN 
	province_totals AS pt
	ON ct.province_name = pt.province_name
GROUP BY
	ct.province_name
ORDER BY
	ct.province_name;
    
-- Run the CTE as to get the actual required columns
SELECT * FROM province_totals;

-- Aggregation by Distinct Towns
DROP TEMPORARY TABLE IF EXISTS town_aggregated_water_access;
CREATE TEMPORARY TABLE town_aggregated_water_access
WITH town_totals AS ( -- This CTE calculates the population of each town
	SELECT
		province_name,
        town_name,
        SUM(number_of_people_served) AS total_people_served
	FROM combined_analytics_table
	GROUP BY 
		province_name,
        town_name
	)
SELECT
	ct.province_name,
    ct.town_name,
    ROUND((SUM(CASE WHEN type_of_water_source = 'river' 
		THEN number_of_people_served ELSE 0 END) * 100.0 / tt.total_people_served), 0) AS river,
	ROUND((SUM(CASE WHEN type_of_water_source = 'shared_tap' 
		THEN number_of_people_served ELSE 0 END) * 100.0 /tt.total_people_served), 0) AS shared_tap,
	ROUND((SUM(CASE WHEN type_of_water_source = 'tap_in_home' 
		THEN number_of_people_served ELSE 0 END) * 100.0 /tt.total_people_served), 0) AS tap_in_home,
    ROUND((SUM(CASE WHEN type_of_water_source = 'tap_in_home_broken' 
		THEN number_of_people_served ELSE 0 END) * 100.0 /tt.total_people_served), 0) AS tap_in_home_broken,
     ROUND((SUM(CASE WHEN type_of_water_source = 'well' 
		THEN number_of_people_served ELSE 0 END) * 100.0 /tt.total_people_served), 0) AS well  
FROM 
	md_water_services.combined_analytics_table AS ct
JOIN -- Since the town names are not unique, we have to join on a composite key
	town_totals AS tt
	ON ct.province_name = tt.province_name 
    AND ct.town_name = tt.town_name
GROUP BY
	ct.province_name,
    ct.town_name
ORDER BY
	ct.town_name;

SELECT * FROM town_aggregated_water_access;
-- WHERE province_name = 'Sokoto'

-- Which town has the highest ratio of people who have taps, but have no running water?
SELECT
	province_name,
    town_name,
    ROUND(tap_in_home_broken / (tap_in_home + tap_in_home_broken) * 100, 0) AS percentage_of_inactive_taps
FROM town_aggregated_water_access
ORDER BY percentage_of_inactive_taps DESC;

-- Where river s are the predominant source of water
SELECT * FROM combined_analytics_table;

-- This query creates Project_progress report
CREATE TABLE Project_progress (
	Project_id SERIAL PRIMARY KEY,
    Source_id VARCHAR(20) NOT NULL REFERENCES water_source(source_id) ON DELETE CASCADE ON UPDATE CASCADE,
    Address VARCHAR(50),
    Town VARCHAR(30),
    Province VARCHAR(30),
    Source_type VARCHAR(50),
    Improvement VARCHAR(50),
    Source_status VARCHAR(50) DEFAULT 'Backlog' CHECK(Source_status IN('Backlog', 'In Progress', 'Complete')),
    Date_of_completion DATE,
    Comments TEXT
);

-- Queries to be entered into the Project Progress Table
INSERT INTO project_progress (Source_id, Address, Town, Province, Source_type, Improvement)
SELECT
	w.source_id,
	l.address,
    l.town_name,
    l.province_name,
    w.type_of_water_source,
-- Wells interventions depending on its condition whether Chemically or Biologically contaminated
    CASE
		WHEN p.results = 'Contaminated: Chemical' THEN 'Install RO filter'
        WHEN p.results = 'Contaminated: Biological' THEN 'Install UV and RO filter'
        WHEN w.type_of_water_source = 'river' THEN 'Drill Well'
        WHEN w.type_of_water_source = 'shared_tap' AND v.time_in_queue >= 30 
			THEN CONCAT('Install ', FLOOR(v.time_in_queue / 30), ' taps nearby')
		WHEN w.type_of_water_source = 'tap_in_home_broken' 
			THEN 'Diagnose local infrastructure'
        ELSE NULL
	END AS Improvement
FROM water_source AS w
LEFT JOIN
	well_pollution AS p ON w.source_id = p.source_id
LEFT JOIN 
	visits AS v ON w.source_id = v.source_id
LEFT JOIN 
	location AS l ON l.location_id = v.location_id
WHERE
	v.visit_count = 1
    AND ( p.results != 'Clean'
    OR w.type_of_water_source IN ('tap_in_home_broken', 'river')
    OR w.type_of_water_source = 'shared_tap' AND V.time_in_queue >= 30)
    



