-- Textile Production Analysis: SQL queries (SQLite)
-- Table: production (1,000 rows). One row = one production run.

-- Q1. Overall defect rate and key averages
SELECT COUNT(*) AS runs,
       SUM(production_count) AS total_units,
       SUM(defect_count) AS total_defects,
       ROUND(100.0 * SUM(defect_count) / SUM(production_count), 2) AS defect_rate_pct,
       ROUND(AVG(energy_usage_kwh), 1) AS avg_energy_kwh
FROM production;

-- Q2. Defect rate by machine speed band
SELECT CASE WHEN machine_speed_rpm < 1400 THEN '1. Below 1400'
            WHEN machine_speed_rpm < 1600 THEN '2. 1400-1599'
            ELSE '3. 1600+' END AS speed_band,
       COUNT(*) AS runs,
       ROUND(100.0 * SUM(defect_count) / SUM(production_count), 2) AS defect_rate_pct
FROM production
GROUP BY speed_band
ORDER BY speed_band;

-- Q3. Defect rate and alert rate by time since last maintenance
SELECT CASE WHEN hours_since_last_maintenance < 50 THEN '1. 0-49 h'
            WHEN hours_since_last_maintenance < 100 THEN '2. 50-99 h'
            WHEN hours_since_last_maintenance < 150 THEN '3. 100-149 h'
            ELSE '4. 150+ h' END AS maintenance_band,
       COUNT(*) AS runs,
       ROUND(100.0 * SUM(defect_count) / SUM(production_count), 2) AS defect_rate_pct,
       ROUND(100.0 * AVG(maintenance_required), 1) AS maintenance_needed_pct
FROM production
GROUP BY maintenance_band
ORDER BY maintenance_band;

-- Q4. Do high-vibration runs have more defects? (subquery vs. average)
SELECT CASE WHEN vibration_level > (SELECT AVG(vibration_level) FROM production)
            THEN 'Above-average vibration' ELSE 'Average or below' END AS vibration_group,
       COUNT(*) AS runs,
       ROUND(100.0 * SUM(defect_count) / SUM(production_count), 2) AS defect_rate_pct,
       ROUND(AVG(energy_usage_kwh), 1) AS avg_energy_kwh
FROM production
GROUP BY vibration_group;

-- Q5. Energy used per unit produced, by temperature band
SELECT CASE WHEN temperature_c < 70 THEN '1. Below 70 C'
            WHEN temperature_c < 80 THEN '2. 70-79 C'
            ELSE '3. 80 C+' END AS temp_band,
       COUNT(*) AS runs,
       ROUND(SUM(energy_usage_kwh) / SUM(production_count), 3) AS kwh_per_unit
FROM production
GROUP BY temp_band
ORDER BY temp_band;

-- Q6. Alert effectiveness: defect rate when an alert was / was not triggered
SELECT alert_triggered,
       COUNT(*) AS runs,
       ROUND(100.0 * SUM(defect_count) / SUM(production_count), 2) AS defect_rate_pct,
       ROUND(AVG(hours_since_last_maintenance), 1) AS avg_hours_since_maint
FROM production
GROUP BY alert_triggered;

-- Q7. Top 10 worst runs by defect rate (window function)
SELECT run_id, machine_speed_rpm, temperature_c, production_count, defect_count,
       ROUND(100.0 * defect_count / production_count, 1) AS defect_rate_pct,
       RANK() OVER (ORDER BY 1.0 * defect_count / production_count DESC) AS defect_rank
FROM production
ORDER BY defect_rank
LIMIT 10;

-- Q8. Runs flagged for maintenance but with no alert (possible monitoring gap)
SELECT COUNT(*) AS runs_flagged_no_alert,
       ROUND(AVG(vibration_level), 3) AS avg_vibration,
       ROUND(AVG(hours_since_last_maintenance), 1) AS avg_hours_since_maint
FROM production
WHERE maintenance_required = 1 AND alert_triggered = 0;
