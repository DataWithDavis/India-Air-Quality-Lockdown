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
-- Finding: Delhi was the worst (108.5), then Patna (104.4).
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
-- Finding: Ahmedabad had the most in one year (277 days in 2018).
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
-- Finding: every city was lower in 2020. Delhi went from 86.2 to 48.5.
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
-- Finding: Ahmedabad improved most (-62.1%), Mumbai least (-0.6%).
-- Guwahati's -25.6% comes mostly from one strange reading on 4 May 2019.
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
-- Finding: for 22 of the 26 cities it is November, December or January.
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
-- Finding: yes. It was already 15.8% lower before, and 36.0% lower during.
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


-- ---------------------------------------------------------------------
-- Q7. What % of days had PM2.5 above 60 (India's daily limit)?
-- Step 1 finds the cities with enough days in both years (same as Q3).
-- Step 2 counts their days, and how many of those days were above 60.
-- Finding: 29.6% of days in 2019, only 9.0% during the lockdown.
-- ---------------------------------------------------------------------
WITH good_cities AS (
    SELECT city
    FROM city_day
    WHERE date BETWEEN '2019-03-25' AND '2019-05-31'
       OR date BETWEEN '2020-03-25' AND '2020-05-31'
    GROUP BY city
    HAVING COUNT(CASE WHEN YEAR(date) = 2019 THEN pm25 END) >= 50
       AND COUNT(CASE WHEN YEAR(date) = 2020 THEN pm25 END) >= 50
)
SELECT YEAR(c.date)                                  AS year,
       COUNT(c.pm25)                                 AS days_measured,
       COUNT(CASE WHEN c.pm25 > 60 THEN 1 END)       AS days_above_60,
       ROUND(COUNT(CASE WHEN c.pm25 > 60 THEN 1 END) * 100
             / COUNT(c.pm25), 1)                     AS percent_above_60
FROM city_day AS c
JOIN good_cities AS g ON c.city = g.city
WHERE c.date BETWEEN '2019-03-25' AND '2019-05-31'
   OR c.date BETWEEN '2020-03-25' AND '2020-05-31'
GROUP BY YEAR(c.date)
ORDER BY year;


-- ---------------------------------------------------------------------
-- Q8. Did the drop get smaller when the lockdown rules were relaxed?
-- The lockdown had 4 phases. Each phase is compared with the same dates
-- in 2019. DATE_FORMAT(date, '%m-%d') gives only the month and day,
-- so one CASE works for both years.
-- Finding: yes. The drop was about 43% in phases 2 and 3, and only
-- 24% in phase 4, when many rules were relaxed.
-- ---------------------------------------------------------------------
WITH good_cities AS (
    SELECT city
    FROM city_day
    WHERE date BETWEEN '2019-03-25' AND '2019-05-31'
       OR date BETWEEN '2020-03-25' AND '2020-05-31'
    GROUP BY city
    HAVING COUNT(CASE WHEN YEAR(date) = 2019 THEN pm25 END) >= 50
       AND COUNT(CASE WHEN YEAR(date) = 2020 THEN pm25 END) >= 50
),
with_phase AS (
    SELECT c.city,
           YEAR(c.date) AS year,
           c.pm25,
           CASE
               WHEN DATE_FORMAT(c.date, '%m-%d') <= '04-14' THEN 'Phase 1 (25 Mar - 14 Apr)'
               WHEN DATE_FORMAT(c.date, '%m-%d') <= '05-03' THEN 'Phase 2 (15 Apr - 3 May)'
               WHEN DATE_FORMAT(c.date, '%m-%d') <= '05-17' THEN 'Phase 3 (4 - 17 May)'
               ELSE 'Phase 4 (18 - 31 May)'
           END AS phase
    FROM city_day AS c
    JOIN good_cities AS g ON c.city = g.city
    WHERE c.date BETWEEN '2019-03-25' AND '2019-05-31'
       OR c.date BETWEEN '2020-03-25' AND '2020-05-31'
),
city_phase AS (
    SELECT city,
           phase,
           AVG(CASE WHEN year = 2019 THEN pm25 END) AS avg_2019,
           AVG(CASE WHEN year = 2020 THEN pm25 END) AS avg_2020
    FROM with_phase
    GROUP BY city, phase
)
SELECT phase,
       ROUND(AVG((avg_2020 - avg_2019) / avg_2019 * 100), 1) AS change_percent
FROM city_phase
GROUP BY phase
ORDER BY phase;
