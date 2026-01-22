# Orbidi – Data Engineer Technical Challenge (Part 2)

This repository contains my solution for the **Data Engineer technical challenge**.  
The goal of the project is to design and implement an end-to-end analytical pipeline on **Google Cloud Platform**, covering infrastructure provisioning, data ingestion, transformation, and data consumption through BI.

The solution focuses on **reproducibility, clarity, and maintainability**, following DataOps and analytics engineering best practices.

---

## Delivery

- **Architecture Diagram (Part 1 – PDF)**:  
  Delivered via email (TC Gaston_Costap1.pdf)

- **Looker Studio Dashboard**: 
https://lookerstudio.google.com/reporting/34524779-4339-45c8-9622-793883c3210c

---

## Challenge Objective

The objective of this challenge is to analyze whether **weather conditions** (precipitation and temperature) have an impact on **taxi trip duration** in Chicago.

The final output is an analytical dataset and a BI dashboard that allows stakeholders to explore:
- Average trip duration under different weather conditions
- Trip volume distribution across the day
- The relationship between precipitation, temperature, and trip behavior

---

## Architecture (High-Level)

**Data Sources**
- Public dataset:  
  `bigquery-public-data.chicago_taxi_trips.taxi_trips`
- Weather data:  
  Open-Meteo API (hourly weather data for Chicago)

**Data Layers**
- **Raw layer**
  - `raw_us.raw_weather_hourly`
  - `raw_us.taxi_trips_2023`
- **Analytics layer**
  - `analytics_us.stg_weather_hourly`
  - `analytics_us.stg_taxi_trips`
  - `analytics_us.mart_taxi_weather_hourly`

**Processing & Serving**
- Data ingestion via **Cloud Run Jobs**
- Transformations using **dbt**
- Infrastructure managed with **Terraform**
- BI consumption via **Looker Studio**

---

## BigQuery Region Consideration (US vs EU)

The public dataset `bigquery-public-data.chicago_taxi_trips` is hosted in the **US** region.

Since **BigQuery does not allow cross-region queries**, all datasets created for this challenge (`raw_us` and `analytics_us`) are deployed in the **US region** to ensure compatibility and reproducibility.

This decision avoids cross-region errors and keeps the pipeline fully automated.

---

## Main Components

### 1 Weather Ingestion (Cloud Run Job)

- **Job name**: `weather-ingestor`
- **Source**: Open-Meteo API
- **Granularity**: Hourly
- **Behavior**:
  - Initial backfill from `HIST_START` until yesterday
  - Daily incremental ingestion (previous day)
  - Idempotent loads using date-based partitioning

**Destination table**:
- `dauntless-gate-484822-j5.raw_us.raw_weather_hourly`

---

### 2 Data Transformations (dbt on Cloud Run)

- **Job name**: `dbt-runner`
- Executes:
  - `dbt run`
  - `dbt test`

**Models**
- Staging models (views):
  - `stg_weather_hourly`
  - `stg_taxi_trips`
- Mart model (table):
  - `mart_taxi_weather_hourly`

The mart model joins taxi trips and weather data at **hour level** and exposes business-ready metrics.

---

### 3 Analytical Output for BI

Final table used by Looker Studio:

dauntless-gate-484822-j5.analytics_us.mart_taxi_weather_hourly

Key fields include:
- `avg_trip_minutes`
- `median_trip_minutes`
- `trip_count`
- `precipitation_bucket`
- `temperature_bucket`
- `trip_hour`
- `trip_date`
- `company`
- `weather_code`

## 4 Repository Structure

.
├── terraform/          # Infrastructure as Code (GCP)

├── ingestion/          # Weather ingestion service (Python + Docker)

├── dbt/                # dbt project (models, sources, tests)

├── dbt_runner/         # Cloud Run container to execute dbt

├── README.md

└── .gitignore

## 5 How to Run the Project
Prerequisites

Google Cloud project: dauntless-gate-484822-j5

gcloud CLI authenticated
terraform installed
docker installed (Docker Desktop on Windows)

1. Deploy Infrastructure

From the terraform/ directory:

terraform init
terraform apply -var="project_id=dauntless-gate-484822-j5"

2.  Build & Push Docker Images

Weather ingestor

docker build -t europe-west1-docker.pkg.dev/dauntless-gate-484822-j5/orbidi-challenge/weather-ingestor:latest ingestion
docker push europe-west1-docker.pkg.dev/dauntless-gate-484822-j5/orbidi-challenge/weather-ingestor:latest


dbt runner

docker build -t europe-west1-docker.pkg.dev/dauntless-gate-484822-j5/orbidi-challenge/dbt-runner:latest -f dbt_runner/Dockerfile .
docker push europe-west1-docker.pkg.dev/dauntless-gate-484822-j5/orbidi-challenge/dbt-runner:latest

3. Execute Jobs Manually (Validation)
gcloud run jobs execute weather-ingestor --region europe-west1
gcloud run jobs execute dbt-runner --region europe-west1

4. Scheduling

weather-ingestor can be scheduled daily to ingest the previous day
dbt-runner can be triggered after ingestion to refresh analytics

5. Validation Example

A simple check shows a consistent relationship between precipitation and trip duration:

No precipitation → ~23.3 minutes average duration

Heavy precipitation (>5 mm) → ~24.3 minutes average duration



6. Security Considerations (Optional)

The field payment_type is kept in staging models.

Due to lack of time, I was unable to deal with the optional part of the challenge.
I propose two possible implementation alternatives:

1.secure view 
The payment_type is treated as sensitive. The BI layer consumes a secure view excluding this field, while access to the full mart is restricted to my user only. This is a simple and quick method.

2.Polici Tag
The second option is more complex and would involve the use of Data Catalog. A Policy Tag would be created and applied in BigQuery to the payment_type column. Then, in IAM, permission would be granted to me or to users enabled on this policy tag.

Improvements

Full orchestration of ingestion → transformation (Cloud Scheduler / Composer)
Extended data quality and observability checks

Data catalog and lineage integration

Domain ownership and data contracts aligned with a Data Mesh approach
