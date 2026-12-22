-- AirGuard 360 | MySQL 8.x

CREATE DATABASE IF NOT EXISTS airguard360;
USE airguard360;

-- Optional: retain original selected CSV columns in staging.
CREATE TABLE IF NOT EXISTS stg_air_quality (
    observation_date VARCHAR(50),
    city VARCHAR(255),
    station_count VARCHAR(50),
    air_quality VARCHAR(100),
    aqi_value VARCHAR(50),
    prominent_pollutant VARCHAR(255)
);

CREATE TABLE IF NOT EXISTS dim_city (
    city_id INT AUTO_INCREMENT PRIMARY KEY,
    city_name VARCHAR(255) NOT NULL UNIQUE
);
CREATE TABLE IF NOT EXISTS dim_date (
    date_id DATE PRIMARY KEY,
    year_number INT,
    quarter_number INT,
    month_number INT,
    month_name VARCHAR(20),
    day_number INT,
    day_name VARCHAR(20)
);
CREATE TABLE IF NOT EXISTS dim_aqi_category (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE IF NOT EXISTS dim_pollutant (
    pollutant_id INT AUTO_INCREMENT PRIMARY KEY,
    pollutant_name VARCHAR(255) NOT NULL UNIQUE
);
CREATE TABLE IF NOT EXISTS fact_air_quality (
    observation_id BIGINT PRIMARY KEY,
    date_id DATE NOT NULL,
    city_id INT NOT NULL,
    category_id INT,
    pollutant_id INT,
    station_count INT,
    aqi_value INT,
    FOREIGN KEY (date_id) REFERENCES dim_date(date_id),
    FOREIGN KEY (city_id) REFERENCES dim_city(city_id),
    FOREIGN KEY (category_id) REFERENCES dim_aqi_category(category_id),
    FOREIGN KEY (pollutant_id) REFERENCES dim_pollutant(pollutant_id)
);

SELECT 'dim_aqi_category' AS tbl, COUNT(*) AS row_count FROM dim_aqi_category
UNION ALL SELECT 'dim_city', COUNT(*) FROM dim_city
UNION ALL SELECT 'dim_date', COUNT(*) FROM dim_date
UNION ALL SELECT 'dim_pollutant', COUNT(*) FROM dim_pollutant
UNION ALL SELECT 'fact_air_quality', COUNT(*) FROM fact_air_quality
UNION ALL SELECT 'stg_air_quality', COUNT(*) FROM stg_air_quality;

SELECT COUNT(*) FROM fact_air_quality f
LEFT JOIN dim_city c ON f.city_id = c.city_id
LEFT JOIN dim_date d ON f.date_id = d.date_id
LEFT JOIN dim_aqi_category a ON f.category_id = a.category_id
LEFT JOIN dim_pollutant p ON f.pollutant_id = p.pollutant_id
WHERE c.city_id IS NULL OR d.date_id IS NULL
   OR a.category_id IS NULL OR p.pollutant_id IS NULL;

SELECT * FROM fact_air_quality LIMIT 10;
SELECT MIN(aqi_value), MAX(aqi_value), SUM(aqi_value IS NULL) FROM fact_air_quality;