-- =====================================================================
-- FILE 1 OF 2: CREATE THE DATABASE AND LOAD THE CSV FILE
-- Run this file ONCE. Running it again deletes the table and reloads it.
--
-- BEFORE YOU RUN:
--   1. Change the folder path in the LOAD DATA line to YOUR folder.
--   2. Log in as root. "SET GLOBAL" needs admin rights.
--   3. If you see "Loading local data is disabled", add
--      OPT_LOCAL_INFILE=1 to your MySQL Workbench connection
--      (Edit Connection > Advanced > Others) and connect again.
-- =====================================================================

CREATE DATABASE IF NOT EXISTS air_quality;
USE air_quality;

DROP TABLE IF EXISTS city_day;

-- One row per city per day
CREATE TABLE city_day (
  city       VARCHAR(50),
  date       DATE,
  pm25       DECIMAL(10,2),
  pm10       DECIMAL(10,2),
  no         DECIMAL(10,2),
  no2        DECIMAL(10,2),
  nox        DECIMAL(10,2),
  nh3        DECIMAL(10,2),
  co         DECIMAL(10,2),
  so2        DECIMAL(10,2),
  o3         DECIMAL(10,2),
  benzene    DECIMAL(10,2),
  toluene    DECIMAL(10,2),
  xylene     DECIMAL(10,2),
  aqi        INT,
  aqi_bucket VARCHAR(20),
  PRIMARY KEY (city, date)
);

-- Allow MySQL to read files from your computer
SET GLOBAL local_infile = 1;

-- Missing values are empty in the CSV, so NULLIF turns '' into NULL
LOAD DATA LOCAL INFILE 'C:/Users/ASUS/OneDrive/Desktop/data analytics/Air Quality Analysis project/data/raw/city_day.csv'
INTO TABLE city_day
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(city, date, @pm25, @pm10, @no, @no2, @nox, @nh3, @co, @so2, @o3,
 @benzene, @toluene, @xylene, @aqi, @aqi_bucket)
SET pm25       = NULLIF(@pm25, ''),
    pm10       = NULLIF(@pm10, ''),
    no         = NULLIF(@no, ''),
    no2        = NULLIF(@no2, ''),
    nox        = NULLIF(@nox, ''),
    nh3        = NULLIF(@nh3, ''),
    co         = NULLIF(@co, ''),
    so2        = NULLIF(@so2, ''),
    o3         = NULLIF(@o3, ''),
    benzene    = NULLIF(@benzene, ''),
    toluene    = NULLIF(@toluene, ''),
    xylene     = NULLIF(@xylene, ''),
    aqi        = NULLIF(@aqi, ''),
    aqi_bucket = NULLIF(@aqi_bucket, '');

-- Check: should be 29531 rows, 26 cities, 24933 PM2.5 readings
SELECT COUNT(*)             AS total_rows,
       COUNT(DISTINCT city) AS total_cities,
       COUNT(pm25)          AS pm25_readings,
       MIN(date)            AS first_day,
       MAX(date)            AS last_day
FROM city_day;
