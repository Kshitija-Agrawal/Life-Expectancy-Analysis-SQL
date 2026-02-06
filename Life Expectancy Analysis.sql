CREATE DATABASE life_expectancy_db;

USE life_expectancy_db;

CREATE TABLE life_expectancy (
    country VARCHAR(100),
    year INT,
    status VARCHAR(20),
    life_expectancy FLOAT,
    adult_mortality FLOAT,
    infant_deaths INT,
    alcohol DOUBLE,
    percentage_expenditure FLOAT,
    hepatitis_b FLOAT,
    measles INT,
    bmi FLOAT,
    under_five_deaths INT,
    polio FLOAT,
    total_expenditure FLOAT,
    diphtheria FLOAT,
    hiv_aids FLOAT,
    gdp FLOAT,
    population BIGINT,
    thinness_1_19 FLOAT,
    thinness_5_9 FLOAT,
    income_composition FLOAT,
    schooling FLOAT
);

SHOW VARIABLES LIKE "secure_file_priv";

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 9.4/Uploads/Life Expectancy Data.csv'
INTO TABLE life_expectancy
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(@country,@year,@status,@life,@adult,@infant,@alcohol,@percent,@hep,@measles,
 @bmi,@under5,@polio,@total,@diph,@hiv,@gdp,@pop,@thin1,@thin2,@income,@school)

SET
country = @country,
year = NULLIF(@year,''),
status = @status,
life_expectancy = NULLIF(@life,''),
adult_mortality = NULLIF(@adult,''),
infant_deaths = NULLIF(@infant,''),
alcohol = NULLIF(@alcohol,''),
percentage_expenditure = NULLIF(@percent,''),
hepatitis_b = NULLIF(@hep,''),
measles = NULLIF(@measles,''),
bmi = NULLIF(@bmi,''),
under_five_deaths = NULLIF(@under5,''),
polio = NULLIF(@polio,''),
total_expenditure = NULLIF(@total,''),
diphtheria = NULLIF(@diph,''),
hiv_aids = NULLIF(@hiv,''),
gdp = NULLIF(@gdp,''),
population = NULLIF(@pop,''),
thinness_1_19 = NULLIF(@thin1,''),
thinness_5_9 = NULLIF(@thin2,''),
income_composition = NULLIF(@income,''),
schooling = CASE
              WHEN TRIM(@school) REGEXP '^[0-9.]+$'
              THEN TRIM(@school)
              ELSE NULL
            END;

# verify import	(check row count)	
SELECT COUNT(*) FROM life_expectancy;

# Preview Data (load first 10 rows)
select * from life_expectancy limit 10;

# Checking null values
SELECT
COUNT(*) AS total_rows,
COUNT(life_expectancy) AS life_non_null,
COUNT(gdp) AS gdp_non_null,
COUNT(schooling) AS school_non_null
FROM life_expectancy;

# Remove negative GDP
DELETE FROM life_expectancy
WHERE gdp < 0;

# Delete Life Expectancy < 20 
DELETE FROM life_expectancy
WHERE life_expectancy < 20;

# Replacing schooling with average
UPDATE life_expectancy
SET schooling = (
    SELECT avg_school
    FROM (
        SELECT AVG(schooling) AS avg_school
        FROM life_expectancy
        WHERE schooling IS NOT NULL
    ) AS temp
)
WHERE schooling IS NULL;

# Replacing Life Expectancy with average
UPDATE life_expectancy
SET life_expectancy = (
    SELECT avg_val
    FROM (
        SELECT AVG(life_expectancy) AS avg_val
        FROM life_expectancy
        WHERE life_expectancy IS NOT NULL
    ) AS t
)
WHERE life_expectancy IS NULL;

# Replacing GDP with average
UPDATE life_expectancy
SET gdp = (
    SELECT avg_val
    FROM (
        SELECT AVG(gdp) AS avg_val
        FROM life_expectancy
        WHERE gdp IS NOT NULL
    ) AS t
)
WHERE gdp IS NULL;

# check missing again
SELECT
COUNT(*) total,
COUNT(life_expectancy) AS life_non_null,
COUNT(gdp) AS gdp_non_null,
COUNT(schooling) school_not_null
FROM life_expectancy;

# Exploratory Data Analysis (EDA)

## Highest Life Expectancy Countries
SELECT country, MAX(life_expectancy) AS max_life
FROM life_expectancy
GROUP BY country
ORDER BY max_life DESC
LIMIT 10;

## Lowest Life Expectancy Countries
SELECT country, MIN(life_expectancy) AS min_life
FROM life_expectancy
GROUP BY country
ORDER BY min_life
LIMIT 10;

## Developed vs Developing Comparison
SELECT status,
ROUND(AVG(life_expectancy),2) AS avg_life
FROM life_expectancy
GROUP BY status;

## GDP Impact on Life Expectancy
SELECT
ROUND(AVG(gdp),0) AS avg_gdp,
ROUND(AVG(life_expectancy),2) AS avg_life
FROM life_expectancy;

## Top 10 Countries by GDP
SELECT country, MAX(gdp) AS gdp
FROM life_expectancy
GROUP BY country
ORDER BY gdp DESC
LIMIT 10;

## Schooling Impact
SELECT
ROUND(AVG(schooling),1) AS avg_school,
ROUND(AVG(life_expectancy),2) AS avg_life
FROM life_expectancy;

## Yearly Trend
SELECT year,
ROUND(AVG(life_expectancy),2) AS avg_life
FROM life_expectancy
GROUP BY year
ORDER BY year;

## Mortality vs Life Expectancy
SELECT
ROUND(AVG(adult_mortality),2) AS avg_mortality,
ROUND(AVG(life_expectancy),2) AS avg_life
FROM life_expectancy;

## Disease Impact (HIV)
SELECT
ROUND(AVG(hiv_aids),2) AS avg_hiv,
ROUND(AVG(life_expectancy),2) AS avg_life
FROM life_expectancy;

## Top 10 Performing countries overall
SELECT country,
ROUND(AVG(life_expectancy),2) AS life,
ROUND(AVG(gdp),0) AS gdp,
ROUND(AVG(schooling),1) AS schooling
FROM life_expectancy
GROUP BY country
ORDER BY life DESC
LIMIT 10;

## Top 10 healthiest countries
SELECT country, MAX(life_expectancy) AS max_life
FROM life_expectancy
GROUP BY country
ORDER BY max_life DESC
LIMIT 10;

## GDP Impact 
SELECT
CASE
 WHEN gdp < 1000 THEN 'Low'
 WHEN gdp BETWEEN 1000 AND 10000 THEN 'Medium'
 ELSE 'High'
END AS gdp_group,
ROUND(AVG(life_expectancy),2) AS avg_life
FROM life_expectancy
GROUP BY gdp_group;

## 10 Highest infant deaths
SELECT country,
SUM(infant_deaths) AS total_deaths
FROM life_expectancy
GROUP BY country
ORDER BY total_deaths DESC
LIMIT 10;

## Health Risk Factors Analysis

### Alcohol vs Life
SELECT
    ROUND(AVG(alcohol),2) AS avg_alcohol,
    ROUND(AVG(life_expectancy),2) AS avg_life
FROM life_expectancy
GROUP BY alcohol
ORDER BY alcohol;

### HIV vs Life
SELECT country ,
    ROUND(AVG(hiv_aids),2) AS hiv_rate,
    ROUND(AVG(life_expectancy),2) AS avg_life
FROM life_expectancy
GROUP BY country 
ORDER BY hiv_rate DESC;

## Country Ranking
SELECT
    country,
    ROUND(AVG(life_expectancy),2) AS avg_life,
    DENSE_RANK() OVER (ORDER BY AVG(life_expectancy) DESC) AS rank_position
FROM life_expectancy
GROUP BY country;

## Best Improving Countries (growth over years)
SELECT
    country,
    round(MAX(life_expectancy) - MIN(life_expectancy),2) AS improvement
FROM life_expectancy
GROUP BY country
ORDER BY improvement DESC
LIMIT 10;

## Segmentation
SELECT
    country,
    round(AVG(life_expectancy),2) AS avg_life,
    CASE
        WHEN AVG(life_expectancy) >= 75 THEN 'Safe'
        WHEN AVG(life_expectancy) BETWEEN 60 AND 75 THEN 'Moderate'
        ELSE 'High Risk'
    END AS health_category
FROM life_expectancy
GROUP BY country;




























