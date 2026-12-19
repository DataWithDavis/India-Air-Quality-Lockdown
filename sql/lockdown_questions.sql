-- =====================================================================
-- FILE 2 OF 2: QUESTIONS ABOUT THE LOCKDOWN
-- Safe to run any time (only reads data).
-- Run 01_setup_and_load.sql first.
--
-- Lockdown dates used here: 25 March to 31 May 2020,
-- compared with the same dates in 2019.
-- AVG() and COUNT(pm25) skip NULL values, so missing days are left out.
-- =====================================================================

USE air_quality;


-- ---------------------------------------------------------------------
-- Q1. Which 5 cities had the worst average PM2.5 in 2019?
-- Only cities with at least 180 days of readings, so a city that was
-- measured only in winter doesn't look worse than it is.
-- ---------------------------------------------------------------------
SELECT city,
       ROUND(AVG(pm25), 1) AS avg_pm25,
       COUNT(pm25)         AS days_measured
FROM city_day
WHERE YEAR(date) = 2019
GROUP BY city
HAVING COUNT(pm25) >= 180
ORDER BY avg_pm25 DESC
LIMIT 5;


-- ---------------------------------------------------------------------
-- Q2. How many "Severe" AQI days did each city have per year?
-- (2020 is only January to 1 July)
-- ---------------------------------------------------------------------
SELECT city,
       YEAR(date) AS year,
       COUNT(*)   AS severe_days
FROM city_day
WHERE aqi_bucket = 'Severe'
GROUP BY city, YEAR(date)
ORDER BY city, year;


-- ---------------------------------------------------------------------
-- Q3. Average PM2.5 per city: lockdown vs the same dates in 2019
-- HAVING keeps only cities with at least 50 days in both years (18 cities)
-- ---------------------------------------------------------------------
SELECT city,
       ROUND(AVG(CASE WHEN YEAR(date) = 2019 THEN pm25 END), 1) AS avg_2019,
       ROUND(AVG(CASE WHEN YEAR(date) = 2020 THEN pm25 END), 1) AS avg_2020
FROM city_day
WHERE date BETWEEN '2019-03-25' AND '2019-05-31'
   OR date BETWEEN '2020-03-25' AND '2020-05-31'
GROUP BY city
HAVING COUNT(CASE WHEN YEAR(date) = 2019 THEN pm25 END) >= 50
   AND COUNT(CASE WHEN YEAR(date) = 2020 THEN pm25 END) >= 50
ORDER BY city;


-- ---------------------------------------------------------------------
-- Q4. Rank the cities by how much they improved
-- Same numbers as Q3, then RANK() puts the biggest drop first.
-- ---------------------------------------------------------------------
WITH lockdown AS (
    SELECT city,
           AVG(CASE WHEN YEAR(date) = 2019 THEN pm25 END) AS avg_2019,
           AVG(CASE WHEN YEAR(date) = 2020 THEN pm25 END) AS avg_2020
    FROM city_day
    WHERE date BETWEEN '2019-03-25' AND '2019-05-31'
       OR date BETWEEN '2020-03-25' AND '2020-05-31'
    GROUP BY city
    HAVING COUNT(CASE WHEN YEAR(date) = 2019 THEN pm25 END) >= 50
       AND COUNT(CASE WHEN YEAR(date) = 2020 THEN pm25 END) >= 50
)
SELECT RANK() OVER (ORDER BY (avg_2020 - avg_2019) / avg_2019) AS improvement_rank,
       city,
       ROUND((avg_2020 - avg_2019) / avg_2019 * 100, 1)        AS change_percent
FROM lockdown
ORDER BY improvement_rank;


-- ---------------------------------------------------------------------
-- Q5. For each city, which month of the year has the worst air?
-- All years together. Rank 1 = the month with the highest PM2.5.
-- ---------------------------------------------------------------------
WITH monthly AS (
    SELECT city,
           MONTH(date) AS month_number,
           AVG(pm25)   AS avg_pm25
    FROM city_day
    WHERE pm25 IS NOT NULL
    GROUP BY city, MONTH(date)
),
ranked AS (
    SELECT city,
           month_number,
           avg_pm25,
           RANK() OVER (PARTITION BY city ORDER BY avg_pm25 DESC) AS month_rank
    FROM monthly
)
SELECT city,
       month_number,
       ROUND(avg_pm25, 1) AS avg_pm25
FROM ranked
WHERE month_rank = 1
ORDER BY city;


-- ---------------------------------------------------------------------
-- Q6. Was the air already cleaner BEFORE the lockdown?
-- Average change of the same 18 cities, before and during the lockdown.
-- ---------------------------------------------------------------------
WITH city_avg AS (
    SELECT city,
           AVG(CASE WHEN date BETWEEN '2019-01-01' AND '2019-03-24' THEN pm25 END) AS before_2019,
           AVG(CASE WHEN date BETWEEN '2020-01-01' AND '2020-03-24' THEN pm25 END) AS before_2020,
           AVG(CASE WHEN date BETWEEN '2019-03-25' AND '2019-05-31' THEN pm25 END) AS lockdown_2019,
           AVG(CASE WHEN date BETWEEN '2020-03-25' AND '2020-05-31' THEN pm25 END) AS lockdown_2020
    FROM city_day
    GROUP BY city
    HAVING COUNT(CASE WHEN date BETWEEN '2019-03-25' AND '2019-05-31' THEN pm25 END) >= 50
       AND COUNT(CASE WHEN date BETWEEN '2020-03-25' AND '2020-05-31' THEN pm25 END) >= 50
)
SELECT COUNT(*) AS cities,
       ROUND(AVG((before_2020 - before_2019) / before_2019 * 100), 1)         AS change_before,
       ROUND(AVG((lockdown_2020 - lockdown_2019) / lockdown_2019 * 100), 1)   AS change_during
FROM city_avg;
