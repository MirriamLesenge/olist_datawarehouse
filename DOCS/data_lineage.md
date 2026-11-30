# Olist E-Commerce Data Warehouse – Data Lineage

## 1. Introduction

This document describes the movement and transformation of data throughout the Olist E-Commerce Data Warehouse.

The project uses the Medallion Architecture, which separates data into three main layers:

- **Bronze:** Stores raw data loaded from the original CSV files.
- **Silver:** Cleans, converts, standardises and prepares the data for analysis.
- **Gold:** Stores the final dimensional model, consisting of dimension and fact tables for reporting and analytics.

SQL Server Integration Services (SSIS) is used to automate the ETL process.

## 2. Source Data

The project uses nine original Olist CSV files:

1. olist_customers_dataset.csv
2. olist_geolocation_dataset.csv
3. olist_order_items_dataset.csv
4. olist_order_payments_dataset.csv
5. olist_order_reviews_dataset.csv
6. olist_orders_dataset.csv
7. olist_products_dataset.csv
8. olist_sellers_dataset.csv
9. product_category_name_translation.csv

## 3. Overall Data Lineage

The following diagram illustrates how data moves from the original CSV files through the three Medallion layers.

```mermaid
flowchart TD
    A["9 Olist CSV Source Files"]

    A --> B["BRONZE LAYER<br/>Raw data ingestion"]
    B --> C["SILVER LAYER<br/>Cleaning and transformation"]
    C --> D["GOLD LAYER<br/>Dimensional modelling"]
    D --> E["Analytics and Reporting"]

    B --> B1["Raw source tables"]
    C --> C1["Typed and cleansed tables"]
    D --> D1["Dimension tables"]
    D --> D2["Fact tables"]

    E --> E1["Business intelligence"]
    E --> E2["Sales and payment analysis"]
    E --> E3["Delivery and customer analysis"]
```

## 4. Bronze Layer

The Bronze layer stores the original source data in SQL Server with minimal transformation.

The nine CSV files are loaded into the following tables:

| Source CSV | Bronze table |
|---|---|
| olist_customers_dataset.csv | bronze.olist_customers |
| olist_geolocation_dataset.csv | bronze.olist_geolocation |
| olist_order_items_dataset.csv | bronze.olist_order_items |
| olist_order_payments_dataset.csv | bronze.olist_order_payments |
| olist_order_reviews_dataset.csv | bronze.olist_order_reviews |
| olist_orders_dataset.csv | bronze.olist_orders |
| olist_products_dataset.csv | bronze.olist_products |
| olist_sellers_dataset.csv | bronze.olist_sellers |
| product_category_name_translation.csv | bronze.product_category_name_translation |

The Bronze tables retain source values as raw text and include ETL metadata columns:

- dwh_load_ts
- dwh_source_file
- dwh_batch_id

## 5. Silver Layer

The Silver layer contains cleaned, standardised and typed data derived from Bronze.

| Bronze source | Silver destination |
|---|---|
| bronze.olist_customers | silver.customers |
| bronze.olist_geolocation | silver.geolocation |
| bronze.olist_order_items | silver.order_items |
| bronze.olist_order_payments | silver.order_payments |
| bronze.olist_order_reviews | silver.order_reviews |
| bronze.olist_orders | silver.orders |
| bronze.olist_products | silver.products |
| bronze.olist_sellers | silver.sellers |
| bronze.product_category_name_translation | silver.category_translation |

### Silver transformations

The following transformations are applied during the Silver loading process:

- Data Conversion: Converts raw text values into appropriate SQL data types.
- Conditional Split: Separates valid records from records that fail conversion or validation conditions.
- Error Routing: Invalid records are directed to the ETL error logging structure.
- Lookup: Uses category translation data to enrich product records.
- Derived Column: Creates additional calculated or standardised values where required.
- Geolocation Aggregation: Groups geolocation records by ZIP code prefix and calculates average latitude and longitude to produce one record per ZIP code.
- Data Cleaning: Prepares source values for consistent use in the Gold layer.

## 6. Gold Layer

The Gold layer contains the final star schema used for analytics.

### Dimension tables

| Gold dimension | Purpose |
|---|---|
| gold.dim_customer | Stores customer information and historical customer changes using SCD Type 2. |
| gold.dim_product | Stores product information and English product category descriptions. |
| gold.dim_seller | Stores seller information and geographic references. |
| gold.dim_geography | Stores ZIP code, city, state, latitude and longitude information. |
| gold.dim_date | Provides a continuous calendar date dimension. |
| gold.dim_order_status | Stores order status descriptions. |
| gold.dim_payment | Stores payment type descriptions. |

### Fact tables

| Gold fact | Grain | Purpose |
|---|---|---|
| gold.fact_sales | One row per order item | Stores sales price, freight and delivery-related measures. |
| gold.fact_payments | One row per payment line | Stores payment values and instalment information. |
| gold.fact_reviews | One row per review | Stores customer review scores and review date information. |

### Gold transformations and modelling

- Surrogate keys are generated for dimension tables.
- Unknown dimension members use the key value -1.
- Customer history is maintained using Slowly Changing Dimension Type 2.
- The date dimension covers 2016-01-01 to 2019-12-31.
- Fact tables reference their related dimensions through foreign keys.
- Sales delivery measures include days_to_deliver, delivery_delay_days and is_late.

## 7. Gold Star Schema Lineage

```mermaid
flowchart TD
    A["Silver Layer"]

    A --> B["Dimension Loading"]
    A --> C["Fact Loading"]

    B --> D1["dim_customer"]
    B --> D2["dim_product"]
    B --> D3["dim_seller"]
    B --> D4["dim_geography"]
    B --> D5["dim_date"]
    B --> D6["dim_order_status"]
    B --> D7["dim_payment"]

    C --> F1["fact_sales"]
    C --> F2["fact_payments"]
    C --> F3["fact_reviews"]

    D1 --> F1
    D2 --> F1
    D3 --> F1
    D5 --> F1
    D6 --> F1

    D1 --> F2
    D5 --> F2
    D7 --> F2

    D1 --> F3
    D5 --> F3

    D4 --> D1
    D4 --> D3
```

## 8. SSIS Package Execution Lineage

The ETL pipeline is organised into five SSIS packages.

| Package | Responsibility |
|---|---|
| 00_master.dtsx | Creates the database, schemas and audit/batch logging structures, then orchestrates the remaining packages. |
| 01_bronze_load.dtsx | Creates Bronze tables, loads the CSV files into Bronze and creates the Silver table structures. |
| 02_silver_transform.dtsx | Performs Silver data transformations and loads the cleaned data. |
| 03_gold_dimensions.dtsx | Creates Gold dimension and fact table structures, then loads the Gold dimensions. |
| 04_gold_facts.dtsx | Loads the Gold fact tables. |

### Package execution flow

```mermaid
flowchart TD
    A["00_master.dtsx<br/>Database, schemas and audit setup"]
    B["01_bronze_load.dtsx<br/>Create and load Bronze"]
    C["02_silver_transform.dtsx<br/>Transform and load Silver"]
    D["03_gold_dimensions.dtsx<br/>Create Gold tables and load dimensions"]
    E["04_gold_facts.dtsx<br/>Load Gold facts"]

    A --> B
    B --> C
    C --> D
    D --> E
```

## 9. Audit and Error Handling

The ETL process includes audit and error-handling structures under the etl schema.

These structures support:

- Batch identification and tracking.
- Recording ETL execution information.
- Recording source file information.
- Capturing invalid records and conversion errors.
- Supporting pipeline monitoring and troubleshooting.

## 10. Final Data Destination

After successful execution, the Gold layer provides structured data for business intelligence and analytical reporting.

The final warehouse supports analysis of:

- Sales and revenue performance.
- Product category performance.
- Seller performance.
- Customer purchasing behaviour.
- Payment methods and instalments.
- Customer reviews.
- Delivery performance and late deliveries.

This lineage provides traceability from the original Olist CSV files through the Bronze, Silver and Gold layers to the final analytical warehouse.
