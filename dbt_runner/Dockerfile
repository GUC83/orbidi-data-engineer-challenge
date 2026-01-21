FROM python:3.11-slim

WORKDIR /app

COPY dbt /app/dbt
COPY dbt_runner/run.sh /app/run.sh

RUN pip install dbt-bigquery==1.8.0

ENTRYPOINT ["/app/run.sh"]
