# AirGuard 360 - India Urban Air Quality Intelligence

**Author:** Shane Ruben  
**Domain:** Environmental Data Analytics  
**Period:** January 2022 - December 2023  
**Tools:** MySQL, Power Query, Power BI

AirGuard 360 is an independent portfolio project that explores historical urban air quality in India. It uses a high-coverage subset of published daily Air Quality Index (AQI) observations to compare air quality across selected cities, assess year-to-year changes and examine the frequency of reported prominent pollutant labels.

> **Project scope:** Three Power BI report pages were completed: Overview, City Analysis and Pollutant. Additional originally planned analyses were deferred due to time constraints. This is a historical descriptive study, not a live monitoring system or a CPCB-commissioned project.

## Project objectives

- Summarize average AQI, maximum AQI and the distribution of readings by reported AQI category.
- Compare observed AQI between 2022 and 2023 and identify higher- and lower-average city labels.
- Analyze the frequency of reported prominent pollutant labels and combinations.
- Build a structured relational model and validate observation coverage and consistency.

## Data source and selection

The project uses the research dataset **Air Quality Index for Indian Cities 2015–2023**, version v1 (2024), by Sarath Guttikunda, with curators Sai Krishna Dammalapati, Zeel B. Patel and Nipun Batra. It compiles official daily AQI bulletins from the Central Pollution Control Board (CPCB).

- [Zenodo dataset record](https://zenodo.org/records/11146316)
- [Download source CSV](https://zenodo.org/records/11146316/files/India_AQI_Bulletins_Master.csv?download=1)
- DOI: [10.5281/zenodo.11146316](https://doi.org/10.5281/zenodo.11146316)
- [CPCB National AQI reference, numeric bands (page 20)](https://www.cpcb.nic.in/displaypdf.php?id=bmF0aW9uYWwtYWlyLXF1YWxpdHktaW5kZXgvRklOQUwtUkVQT1JUX0FRSV8ucGRm#page=20)

| Selection or coverage metric | Value |
| --- | ---: |
| Original source observations (2015–2023) | 299,974 |
| Observations in 2022–2023 | 134,413 |
| Distinct city labels in 2022–2023 | 273 |
| Selected city labels | 80 |
| 2022 observed city-days | 28,317 |
| 2023 observed city-days | 28,378 |
| Final observed city-days | 56,695 |
| Expected city-days (80 × 730) | 58,400 |
| Unreported city-days | 1,705 |
| Reporting completeness | 97.08% |
| Minimum observed days per city/year | 329 |

### Selection methodology

1. Restrict the source to calendar years 2022 and 2023.
2. Count distinct reporting dates for each original city label in each year.
3. Rank labels by the smaller annual count (descending), then total reporting days (descending), then city name (ascending).
4. Select the top 80 labels and retain every observed city-day for them in both years.
5. Sort by date and city, assign observation IDs and generate dimension keys.

Chennai was selected naturally (365 reporting days in 2022 and 363 in 2023); Thoothukudi and Puducherry are also included. The source labels remain unchanged. No synthetic observations, random row deletion, interpolation or AQI aggregation was used in constructing the subset.

## Technical workflow

1. **Dataset preparation:** select a two-year high-coverage subset and generate model CSVs.
2. **MySQL:** create tables, import four dimensions before the fact and validate row counts, unique city-date keys and referential integrity.
3. **Power Query:** set dates and numeric/text types, review nulls, duplicates and labels, and check for the known category inconsistency.
4. **Power BI:** model dimensions against the fact table, define analytical measures and build the three report pages.

The original preparation notes describe the import and validation workflow. The PBIX contains the five model tables and a separate measure table; it can be opened in Power BI Desktop. Refreshing an external data connection may require your local MySQL setup and credentials.

## Data model

**Grain:** one reported city-day per fact row. Each dimension filters observations through a one-to-many relationship using its corresponding key.

```mermaid
erDiagram
    DIM_CITY ||--o{ FACT_AIR_QUALITY : city_id
    DIM_DATE ||--o{ FACT_AIR_QUALITY : date_id
    DIM_AQI_CATEGORY ||--o{ FACT_AIR_QUALITY : category_id
    DIM_POLLUTANT ||--o{ FACT_AIR_QUALITY : pollutant_id
    DIM_CITY {
        int city_id PK
        string city_name
    }
    DIM_DATE {
        date date_id PK
    }
    DIM_AQI_CATEGORY {
        int category_id PK
        string category_name
    }
    DIM_POLLUTANT {
        int pollutant_id PK
    }
    FACT_AIR_QUALITY {
        bigint observation_id PK
        date date_id FK
        int city_id FK
        int category_id FK
        int pollutant_id FK
        int station_count
        int aqi_value
    }
```

| CSV | Rows | Purpose |
| --- | ---: | --- |
| `dim_city.csv` | 80 | Original city labels |
| `dim_date.csv` | 730 | Calendar dates and date attributes |
| `dim_aqi_category.csv` | 6 | Reported AQI category lookup |
| `dim_pollutant.csv` | 44 | Prominent pollutant label/combination lookup |
| `fact_air_quality.csv` | 56,695 | Observation IDs, dimension keys, station count, AQI |
| `stg_air_quality.csv` (optional) | 56,695 | Original selected observation fields |

The staging and fact files represent the **same** observations; do not append them or add their row counts together. Use single-direction dimension-to-fact filters and mark the calendar dimension as the date table where configured.

## Data quality and validation

The original preparation notes record the following checks: 56,695 unique city-date keys, no exact duplicates or blank fields in the selected subset, all foreign keys matched, and fact-to-dimension reconstruction matched the selected source observations. These are reported preparation results rather than an independently rerun audit.

One documented source inconsistency is retained for traceability:

| City | Date | AQI | Reported category | Numeric AQI band |
| --- | --- | ---: | --- | --- |
| Delhi | 2023-11-15 | 398 | Severe | Very Poor (301–400) |

The current category charts refer to the reported category dimension. A recommended improvement is a Power Query quality-audit reference query keeping the source category, deriving the numeric category from AQI and flagging mismatches. Do not claim this audit has already been implemented.

## Completed dashboard pages

### 1. AQI Overview

![AirGuard 360 Overview dashboard](dashboards/screenshots/Overview.webp)

- Average AQI **120.08**, within the Moderate numeric band.
- Maximum recorded AQI **494**.
- Exact observation count **56,695** (displayed as 57K).
- Approximately **15.3%** of readings fall into the reported Poor, Very Poor or Severe categories.
- Month, city and year filters; reading counts and average AQI by reported category.

The pie chart titled “Avg AQI” displays proportions of category averages, not the distribution of reading counts. The counts-by-category bar chart is the appropriate distribution visual.

### 2. City Analysis

![AirGuard 360 City Analysis dashboard](dashboards/screenshots/cityAnalysis.webp)

| Metric | Result |
| --- | ---: |
| 2022 observed average AQI | 122.43 |
| 2023 observed average AQI | 117.73 |
| Absolute change (2023 − 2022) | −4.70 AQI points |
| Relative change | −3.84% |

- Greater Noida, Delhi and Faridabad have the highest observed city averages in the selected sample.
- Ramanagara, Puducherry and Thoothukudi appear among the ten lowest-average city labels.
- City table compares annual average AQI and absolute change; filters support month, city and year.

The relative change is calculated as `(117.73 - 122.43) / 122.43 × 100`. It describes observed averages, not a matched-day or equal-city-weighted estimate.

### 3. Pollutant Analysis

![AirGuard 360 Pollutant dashboard](dashboards/screenshots/pollutants.webp)

| Reported prominent pollutant label | Share of readings |
| --- | ---: |
| Coarse dust (PM10) only | 42.70% |
| Fine dust (PM2.5) only | 25.35% |
| Coarse dust (PM10), Fine dust (PM2.5) | 10.36% |
| All remaining labels or combinations (derived from rounded shares) | 21.59% |

- PM10 is the most frequently reported label.
- The two single-pollutant categories together represent **68.05%** of readings.
- The “AVG AQI on Fine Dust Days” KPI displays **167.97**.
- Counts and shares by prominent pollutant label are available with year filtering.

Prominent pollutant labels are categorical descriptions of observations. They are not pollutant concentrations, separate measurements, source apportionment or causal evidence.

## KPI definitions

| KPI | Definition / interpretation |
| --- | --- |
| Average AQI | Arithmetic mean of observed `aqi_value` values in the filter context |
| Maximum AQI | Largest observed `aqi_value` in the filter context |
| Total readings | Number of observed fact rows; not number of physical monitoring stations |
| Reporting completeness | Observed city-days / expected city-days × 100 |
| Annual AQI change | Average AQI 2023 − Average AQI 2022 |
| Relative AQI change | Annual AQI change / 2022 average × 100 |
| Pollutant share | Observations with a given reported label or combination / observed readings × 100 |

Values above are transcribed from the supplied dashboard captures or calculated from displayed values and documented dataset counts. They should not be interpreted as equally weighted city averages. Station count is reported per observation and does not identify unique stations over time.

## Reproduce or explore the project

1. Download the original source from Zenodo using the link above.
2. Reproduce the subset using the selection methodology. If included with your project files, the documented `build_dataset.py` can generate the six CSVs: `python build_dataset.py India_AQI_Bulletins_Master.csv csv`.
3. Use `01_create_tables.sql`, `02_bulk_import_template.sql` and `03_validate.sql` if included in the repository. Import the four dimensions first, then the fact. Alternatively use authorized MySQL Workbench imports with matching field types and headers. Avoid importing over existing records. Check `SHOW VARIABLES LIKE 'secure_file_priv';` before server-side bulk loading and adjust paths and privileges as required.
4. Open `DataAnalysisProject.pbix` in Power BI Desktop. Configure the data source if refreshing; load the five model tables, not the optional staging table.
5. Explore the Overview, City Analysis and Pollutant pages with their interactive filters.

## Recommended repository structure

Place the existing project files at these paths so the dashboard images and document links render on GitHub. SQL and data folders are included only when the corresponding source files are available.

```text
AirGuard-360/
├── README.md
├── DataAnalysisProject.pbix
├── Project_Presentation.pptx
├── Project_Documentation.pdf
├── dashboards/
│   └── screenshots/
│       ├── Overview.webp
│       ├── cityAnalysis.webp
│       └── pollutants.webp
├── csv/                       # Selected model CSVs, if shared
└── sql/                       # Import and validation scripts, if shared
```

- [Power BI report](DataAnalysisProject.pbix)
- [Project presentation](Project_Presentation.pptx)
- [Technical documentation](Project_Documentation.pdf)

## Limitations and recommendations

- Coverage is high but incomplete. Missing city-days are not zero AQI; the selected cities may favour strong monitoring systems and do not represent every Indian city or state equally.
- City labels are preserved and not geocoded. No state metadata, coordinates, pollutant concentrations or individual exposure are available in this model.
- Compare matched calendar days or use equal-city weighting in future to reduce reporting-coverage bias.
- Prioritize further investigation of higher-average city labels and particulate-related observations using station-level, concentration and local contextual evidence.
- Replace the category-mean pie chart with a bar chart of mean AQI or a count-based category share chart. Add an explicit reported-versus-derived category audit.
- Seasonal views and automated refresh are potential extensions, not completed features.

## Attribution

Dataset: Sarath Guttikunda; curators Sai Krishna Dammalapati, Zeel B. Patel and Nipun Batra. *Air Quality Index for Indian Cities 2015–2023*, version v1 (2024), Zenodo. DOI: 10.5281/zenodo.11146316. Original daily bulletin data: Central Pollution Control Board (CPCB), India.

Analysis and visualizations: **Shane Ruben**. This is an independent educational and portfolio project.
