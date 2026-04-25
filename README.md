# Supply Chain Analytics - dbt + Snowflake

[![dbt](https://img.shields.io/badge/dbt-1.7-FF694B?logo=dbt&logoColor=white)](https://www.getdbt.com/)
[![Snowflake](https://img.shields.io/badge/Snowflake-Data%20Warehouse-29B5E8?logo=snowflake&logoColor=white)](https://www.snowflake.com/)
[![SQL](https://img.shields.io/badge/SQL-Analytics-4479A1?logo=postgresql&logoColor=white)](https://en.wikipedia.org/wiki/SQL)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

A production-ready dbt project for supply chain analytics built on Snowflake. This project implements a star schema data model with staging, intermediate, and mart layers to power supply chain reporting and operational insights.

---

## Architecture

### Star Schema Diagram

```
                         ┌──────────────────┐
                         │   dim_dates       │
                         │──────────────────│
                         │ date_key (PK)     │
                         │ full_date         │
                         │ day_of_week       │
                         │ month_name        │
                         │ quarter           │
                         │ year              │
                         └────────┬─────────┘
                                  │
 ┌──────────────────┐    ┌───────┴──────────────┐    ┌──────────────────┐
 │  dim_suppliers    │    │     fct_orders        │    │  dim_products    │
 │──────────────────│    │──────────────────────│    │──────────────────│
 │ supplier_key (PK)│◄───│ order_key (PK)        │───►│ product_key (PK) │
 │ supplier_name    │    │ order_date_key (FK)   │    │ product_name     │
 │ contact_name     │    │ product_key (FK)      │    │ category_name    │
 │ country          │    │ supplier_key (FK)     │    │ unit_price       │
 │ region           │    │ order_quantity        │    │ weight           │
 │ lead_time_days   │    │ order_amount_dollars  │    │ is_active        │
 └──────────────────┘    │ discount_dollars      │    └──────────────────┘
                         │ net_amount_dollars    │
                         └───────┬──────────────┘
                                 │
                    ┌────────────┴───────────────┐
                    │  fct_inventory_movements    │
                    │────────────────────────────│
                    │ movement_key (PK)           │
                    │ product_key (FK)            │
                    │ movement_date_key (FK)      │
                    │ movement_type               │
                    │ quantity_changed             │
                    │ quantity_on_hand             │
                    │ warehouse_location           │
                    └────────────────────────────┘
```

---

## Features

- **Star Schema Design** -- Fact and dimension tables optimized for analytical queries
- **Incremental Models** -- Efficient processing with incremental materialization on fact tables
- **Three-Layer Architecture** -- Staging, intermediate, and marts layers for clean data transformation
- **Custom Tests** -- Singular tests for data quality validation (positive quantities, valid dates)
- **Reusable Macros** -- Schema name generation and unit conversion helpers
- **Seed Data** -- Product category reference data loaded via dbt seeds
- **Sample Data Generator** -- Python script to populate Snowflake with realistic test data

---

## Data Model Overview

```
Raw Sources          Staging              Intermediate             Marts
(Snowflake)          (Views)              (Ephemeral)              (Tables)
─────────────       ─────────────        ─────────────           ─────────────
                    stg_orders      ──►  int_order_items    ──►  fct_orders
RAW.ORDERS     ──►  stg_products         _enriched               fct_inventory
RAW.PRODUCTS   ──►  stg_suppliers   ──►  int_inventory      ──►    _movements
RAW.SUPPLIERS  ──►  stg_inventory        _snapshots              dim_products
RAW.INVENTORY  ──►                                               dim_suppliers
                                                                 dim_dates
```

### Staging Layer (`models/staging/`)
Cleans and standardizes raw source data. Models are materialized as **views** to avoid unnecessary storage. Each model renames columns to a consistent convention, casts data types, and filters out invalid records.

### Intermediate Layer (`models/intermediate/`)
Joins staging models and applies business logic. Models are materialized as **ephemeral** (CTEs inlined into downstream queries). This layer enriches order items with product and supplier details and computes inventory snapshots.

### Marts Layer (`models/marts/`)
Final business-facing tables materialized as **tables** in Snowflake. Contains fact tables (measurable events) and dimension tables (descriptive attributes) in a star schema layout.

---

## Setup Instructions

### Prerequisites

- Python 3.9+
- A Snowflake account with appropriate permissions
- dbt-core and dbt-snowflake installed

### 1. Clone the Repository

```bash
git clone https://github.com/your-org/snowflake-dbt-analytics.git
cd snowflake-dbt-analytics
```

### 2. Install Dependencies

```bash
pip install -r requirements.txt
```

### 3. Configure Snowflake Connection

Copy the example profiles file and fill in your Snowflake credentials:

```bash
cp profiles.yml.example ~/.dbt/profiles.yml
```

Edit `~/.dbt/profiles.yml` with your Snowflake account details:

```yaml
supply_chain_analytics:
  target: dev
  outputs:
    dev:
      type: snowflake
      account: your_account.us-east-1
      user: your_username
      password: your_password
      role: TRANSFORMER
      database: ANALYTICS
      warehouse: TRANSFORMING
      schema: DEV
      threads: 4
```

### 4. Install dbt Packages

```bash
dbt deps
```

### 5. Load Seed Data

```bash
dbt seed
```

### 6. (Optional) Generate Sample Data

```bash
python scripts/generate_sample_data.py
```

---

## Running the Project

### Full Build

```bash
dbt run
```

### Run Specific Layer

```bash
dbt run --select staging
dbt run --select intermediate
dbt run --select marts
```

### Run Tests

```bash
dbt test
```

### Generate Documentation

```bash
dbt docs generate
dbt docs serve
```

### Full Pipeline (build + test)

```bash
dbt build
```

---

## Project Structure

```
snowflake-dbt-analytics/
├── README.md                 # Project documentation
├── requirements.txt          # Python dependencies
├── .gitignore                # Git ignore rules
├── dbt_project.yml           # dbt project configuration
├── profiles.yml.example      # Snowflake connection template
├── packages.yml              # dbt package dependencies
├── models/
│   ├── staging/              # Raw data cleaning (views)
│   ├── intermediate/         # Business logic joins (ephemeral)
│   └── marts/                # Star schema tables (tables)
├── tests/                    # Custom singular tests
├── macros/                   # Reusable SQL macros
├── seeds/                    # Reference data CSVs
├── scripts/                  # Utility scripts
└── analyses/                 # Ad-hoc analytical queries
```

---

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE) for details.
