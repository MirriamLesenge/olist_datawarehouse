# 🛒 Olist E-Commerce Data Warehouse — SSIS Medallion Project

**BrightLearn Data Engineering Project**

An end-to-end e-commerce data warehouse built using Microsoft SQL Server, SQL Server Integration Services (SSIS), T-SQL and the Medallion Architecture.

The project transforms nine raw Brazilian e-commerce CSV datasets into a structured, business-ready data warehouse using Bronze, Silver and Gold layers. It includes data cleansing, dimensional modelling, customer history tracking, ETL orchestration, audit logging, data quality checks and analytical queries.

---

## 📌 Table of Contents

1. [Project Overview](#-project-overview)
2. [Business Problem](#-business-problem)
3. [Dataset](#-dataset)
4. [Tools and Technologies](#-tools-and-technologies)
5. [Solution Architecture](#-solution-architecture)
6. [Repository Structure](#-repository-structure)
7. [Data Warehouse Design](#-data-warehouse-design)
8. [ETL Pipeline and SSIS Packages](#-etl-pipeline-and-ssis-packages)
9. [Medallion Architecture](#-medallion-architecture)
10. [Data Quality and Validation](#-data-quality-and-validation)
11. [Analytical Questions](#-analytical-questions)
12. [Challenges and Solutions](#-challenges-and-solutions)
13. [Design Decisions and Lessons Learned](#-design-decisions-and-lessons-learned)
14. [How to Run the Project](#-how-to-run-the-project)
15. [Project Deliverables](#-project-deliverables)

---

## 🎯 Project Overview

The objective of this project was to build an end-to-end data warehouse for Olist, a Brazilian e-commerce marketplace.

The source system provides nine CSV files containing information about customers, orders, products, sellers, payments, reviews and geolocation.

The task was to transform these independent source files into a reliable analytical environment that supports reporting and business decision-making.

The solution follows the Medallion Architecture:

**Bronze → Silver → Gold**

| Layer | Purpose |
|---|---|
| Bronze | Store raw source data as received |
| Silver | Clean, standardise, validate and transform data |
| Gold | Store business-ready dimensions and fact tables |
| Audit | Track ETL batches, loading activity and errors |

### Project objectives

- Ingest all nine source CSV files into SQL Server.
- Preserve raw source data in the Bronze layer.
- Clean and standardise data in the Silver layer.
- Build a dimensional star schema in the Gold layer.
- Implement surrogate keys and Unknown dimension members.
- Implement Slowly Changing Dimension Type 2 for customers.
- Calculate delivery performance measures.
- Orchestrate ETL execution through SSIS packages.
- Record ETL execution and data quality information.
- Develop analytical queries using the Gold layer.
- Document the solution using draw.io and Mermaid diagrams.

---

## 🏢 Business Problem

Olist operates as a marketplace connecting customers with multiple sellers.

An order can contain several products, and different items within the same order can be fulfilled by different sellers. Customers can also make multiple payments and submit reviews.

These relationships create challenges when analysing revenue, payments, delivery performance and customer satisfaction.

The warehouse was designed to address these challenges by separating sales, payments and reviews into different fact tables and connecting them to reusable dimensions.

The final warehouse provides a structured foundation for answering business questions such as:

- Which product categories generate the most revenue?
- Which sellers generate the highest sales?
- How does late delivery affect customer satisfaction?
- Which customer states experience delivery delays?
- What payment methods are most commonly used?
- How many customers make repeat purchases?

---

## 📦 Dataset

**Brazilian E-Commerce Public Dataset by Olist**

Source: [Olist Dataset — Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

The dataset contains approximately 100,000 orders covering the 2016–2018 period.

Nine source CSV files were used:

| Source file | Description |
|---|---|
| olist_customers_dataset.csv | Customer information and location |
| olist_geolocation_dataset.csv | ZIP code prefixes, latitude and longitude |
| olist_order_items_dataset.csv | Products purchased within orders |
| olist_order_payments_dataset.csv | Payment methods and payment values |
| olist_order_reviews_dataset.csv | Customer reviews and satisfaction scores |
| olist_orders_dataset.csv | Order information, status and timestamps |
| olist_products_dataset.csv | Product attributes and categories |
| olist_sellers_dataset.csv | Seller information and location |
| product_category_name_translation.csv | Portuguese-to-English product category translations |

The original CSV files are kept locally in `data/raw/` and excluded from Git commits through `.gitignore`.

---

## 🧰 Tools and Technologies

| Technology | Purpose |
|---|---|
| SQL Server Developer Edition | Database engine and data warehouse |
| SQL Server Management Studio | SQL development, querying and validation |
| Visual Studio 2022 | SSIS package development |
| SQL Server Integration Services | Data ingestion, transformation and orchestration |
| T-SQL | DDL, transformations, dimension and fact loading, validation |
| draw.io | Architecture, star schema and SSIS flow diagrams |
| Mermaid | Documentation diagrams |
| Git and GitHub | Version control and project submission |
| Power BI Desktop | Optional reporting and visualisation |

---

## 🏗️ Solution Architecture

The project uses a layered architecture to separate raw data ingestion, data cleansing, dimensional modelling and reporting.

### Architecture flow

```mermaid
flowchart TD
    A["9 Olist CSV Source Files"] --> B["SSIS ETL Pipeline"]

    B --> C["BRONZE LAYER<br/>Raw source tables"]
    C --> D["SILVER LAYER<br/>Cleaned and typed tables"]
    D --> E["GOLD LAYER<br/>Dimensions and Facts"]

    E --> F["Analytics Queries"]
    E --> G["Power BI / Reporting"]

    H["AUDIT LAYER<br/>Batch Logs, Load Logs, Error Rows"] -.-> B

    style C fill:#CD7F32,color:#000
    style D fill:#C0C0C0,color:#000
    style E fill:#FFD700,color:#000
    style H fill:#6B7280,color:#fff
    style F fill:#2563EB,color:#fff
    style G fill:#2563EB,color:#fff
```

### Architecture design

- **Source:** Nine original Olist CSV files.
- **Ingestion:** SSIS Flat File Sources and Data Flow Tasks.
- **Bronze:** Raw data is loaded into SQL Server without business transformations.
- **Silver:** Data types, formatting, duplicate handling, lookups and cleansing are applied.
- **Gold:** Business-ready dimensions and facts are created for analytics.
- **Audit:** ETL execution, loading activity and rejected records are tracked.

The architecture separates responsibilities between the layers, making the pipeline easier to maintain, investigate and extend.

---

## 📂 Repository Structure

The repository is organised to separate documentation, source data, SQL scripts, SSIS packages and tests.

```text
olist_ssis_dwh/
│
├── README.md
│
├── data/
│   ├── README.md
│   └── raw/
│       └── (9 original CSV files - excluded from Git)
│
├── docs/
│   ├── architecture.drawio
│   ├── architecture.png
│   ├── star_schema.drawio
│   ├── star_schema.png
│   ├── ssis_flow.drawio
│   ├── ssis_flow.png
│   ├── data_dictionary.md
│   └── data_lineage.md
│
├── sql/
│   ├── 00_create_database.sql
│   ├── 01_create_schemas.sql
│   ├── 02_bronze_ddl.sql
│   ├── 03_silver_ddl.sql
│   ├── 04_gold_ddl.sql
│   ├── 05_etl_audit_ddl.sql
│   └── 06_analytics_queries.sql
│
├── ssis/
│   └── olist_dwh/
│       ├── 00_master.dtsx
│       ├── 01_bronze_load.dtsx
│       ├── 02_silver_transform.dtsx
│       ├── 03_gold_dimensions.dtsx
│       └── 04_gold_facts.dtsx
│
└── tests/
    └── data_quality_checks.sql
```

---

## ⭐ Data Warehouse Design

The Gold layer uses a dimensional model consisting of three fact tables and seven dimension tables.

### Declared fact table grains

The grain defines exactly what one row represents in a fact table.

| Fact table | Declared grain |
|---|---|
| gold.fact_sales | One row per order item |
| gold.fact_payments | One row per payment line per order |
| gold.fact_reviews | One row per review |

### Why three fact tables?

The source data contains different business processes at different levels of detail.

Sales are recorded at the order-item level, while payments and reviews are associated with orders.

Combining these records directly could multiply rows and inflate revenue or payment totals.

For this reason, sales, payments and reviews are stored separately.

**Payment values are not stored in fact_sales.** This prevents incorrect aggregation when an order has multiple items and multiple payment records.

### Dimension tables

| Dimension | Purpose |
|---|---|
| gold.dim_date | Calendar and date analysis |
| gold.dim_customer | Customer information and historical changes |
| gold.dim_product | Product attributes and English categories |
| gold.dim_seller | Seller information |
| gold.dim_geography | ZIP prefix and geographic information |
| gold.dim_order_status | Order status descriptions |
| gold.dim_payment | Payment method descriptions |

### Star schema relationships

```mermaid
erDiagram
    dim_customer ||--o{ fact_sales : customer_key
    dim_product ||--o{ fact_sales : product_key
    dim_seller ||--o{ fact_sales : seller_key
    dim_order_status ||--o{ fact_sales : order_status_key

    dim_date ||--o{ fact_sales : purchase_date_key
    dim_date ||--o{ fact_sales : approved_date_key
    dim_date ||--o{ fact_sales : carrier_date_key
    dim_date ||--o{ fact_sales : delivered_date_key
    dim_date ||--o{ fact_sales : estimated_date_key

    dim_customer ||--o{ fact_payments : customer_key
    dim_payment ||--o{ fact_payments : payment_type_key
    dim_date ||--o{ fact_payments : purchase_date_key

    dim_customer ||--o{ fact_reviews : customer_key
    dim_date ||--o{ fact_reviews : review_date_key
    dim_date ||--o{ fact_reviews : answer_date_key

    dim_geography ||--o{ dim_customer : geography_key
    dim_geography ||--o{ dim_seller : geography_key

    fact_sales {
        int sales_key PK
        string order_id
        int order_item_id
        int customer_key FK
        int product_key FK
        int seller_key FK
        int order_status_key FK
        decimal price
        decimal freight_value
        int days_to_deliver
        int delivery_delay_days
        bit is_late
    }

    fact_payments {
        int payment_key PK
        string order_id
        int customer_key FK
        int payment_type_key FK
        decimal payment_value
    }

    fact_reviews {
        int review_key PK
        string review_id
        string order_id
        int customer_key FK
        int review_score
    }

    dim_customer {
        int customer_key PK
        string customer_unique_id
        string customer_id
        int geography_key FK
        date valid_from
        date valid_to
        bit is_current
    }

    dim_product {
        int product_key PK
        string product_id
        string product_category_name_english
    }

    dim_seller {
        int seller_key PK
        string seller_id
        int geography_key FK
    }

    dim_geography {
        int geography_key PK
        string zip_code_prefix
        string city
        string state
    }

    dim_date {
        int date_key PK
        date full_date
        int calendar_year
        int month_number
    }

    dim_order_status {
        int order_status_key PK
        string order_status
    }

    dim_payment {
        int payment_type_key PK
        string payment_type
    }
```

### Surrogate keys and Unknown members

Each dimension uses a surrogate key rather than relying directly on the source-system business key.

An Unknown member with key `-1` is included in the dimensions.

This allows fact records to retain valid foreign-key relationships when a matching dimension record cannot be found.

### Date dimension

The date dimension is generated through SQL rather than relying only on dates present in the source data.

It covers:

**1 January 2016 – 31 December 2019**

This provides a continuous calendar for reporting and prevents gaps in date-based analysis.

### Customer SCD Type 2

The customer dimension uses `customer_unique_id` as its business key because `customer_id` identifies a customer record associated with an order, rather than consistently identifying a unique person.

Slowly Changing Dimension Type 2 is used to preserve changes in customer city and state.

The dimension tracks:

- `valid_from`
- `valid_to`
- `is_current`

The order purchase timestamp is used as the effective date because the source data does not provide a dedicated customer address-change timestamp.

---

## ⚙️ ETL Pipeline and SSIS Packages

The ETL process is implemented using five SSIS packages.

### Package execution flow

```mermaid
flowchart TD
    A["00_master.dtsx<br/>Master Orchestration"] --> B["01_bronze_load.dtsx"]
    B --> C["02_silver_transform.dtsx"]
    C --> D["03_gold_dimensions.dtsx"]
    D --> E["04_gold_facts.dtsx"]

    B --> L["Audit and Logging"]
    C --> L
    D --> L
    E --> L

    style A fill:#6B7280,color:#fff
    style B fill:#CD7F32,color:#000
    style C fill:#C0C0C0,color:#000
    style D fill:#FFD700,color:#000
    style E fill:#FFD700,color:#000
    style L fill:#6B7280,color:#fff
```

### Package responsibilities

| Package | Responsibility |
|---|---|
| 00_master.dtsx | Creates the database, schemas and batch/audit structures, then orchestrates the pipeline |
| 01_bronze_load.dtsx | Creates Bronze tables, loads the nine CSV files and creates Silver table structures |
| 02_silver_transform.dtsx | Transforms and loads cleaned Silver data |
| 03_gold_dimensions.dtsx | Creates Gold dimension and fact table structures, then loads Gold dimensions |
| 04_gold_facts.dtsx | Loads Gold fact tables |

### SSIS components used

The pipeline uses SSIS components to perform different transformation tasks.

| Component | Purpose |
|---|---|
| Flat File Source | Reads the original CSV files |
| Derived Column | Adds metadata and creates calculated values |
| Data Conversion | Converts raw source values into suitable data types |
| Lookup | Matches business keys to reference data and surrogate keys |
| Conditional Split | Separates valid records from records that require error handling |
| Aggregate | Groups geolocation records to the ZIP-prefix level |
| OLE DB Destination | Loads transformed records into SQL Server |
| Execute SQL Task | Executes DDL, truncation, dimension and fact loading SQL |

### Audit and error handling

The audit layer uses the `etl` schema to support ETL monitoring.

The intended audit responsibilities include:

- Batch execution tracking.
- Table-level loading information.
- Error record capture.
- Monitoring of pipeline execution.

Rejected records are routed to `etl.error_rows` rather than being silently discarded.

---

## 🥉 Medallion Architecture

### Bronze layer — Raw ingestion

The Bronze layer stores the nine original source datasets in SQL Server.

The data is loaded without business cleansing or transformation.

Bronze tables use the `bronze` schema and include metadata columns such as:

- `dwh_load_ts`
- `dwh_source_file`
- `dwh_batch_id`

The Bronze layer provides a raw reference point for downstream transformations and troubleshooting.

### Silver layer — Cleansing and standardisation

The Silver layer transforms the raw source data into structured, typed and more reliable datasets.

The nine Silver tables are:

- `silver.customers`
- `silver.geolocation`
- `silver.order_items`
- `silver.order_payments`
- `silver.order_reviews`
- `silver.orders`
- `silver.products`
- `silver.sellers`
- `silver.category_translation`

Important transformations include:

- Correcting data types.
- Standardising city and state values.
- Cleaning and formatting ZIP code prefixes.
- Converting date columns into appropriate date/time types.
- Standardising payment types.
- Translating product categories into English.
- Aggregating geolocation records.
- Handling invalid records through error routing.
- Preparing source data for dimensional modelling.

### Gold layer — Business-ready model

The Gold layer contains the dimensions and fact tables used for reporting and analytics.

It provides consistent surrogate keys, defined fact grains, historical customer information and derived delivery measures.

---

## 🧪 Data Quality and Validation

Data quality is essential because a technically successful ETL execution does not automatically mean that the resulting data is accurate.

The project includes ten validation requirements.

| No. | Validation | Layer |
|---:|---|---|
| 1 | Bronze row counts reconcile with source CSV record counts | Bronze |
| 2 | No duplicate `review_id` values | Silver |
| 3 | One row per `zip_code_prefix` in geolocation | Silver |
| 4 | No NULL business keys in dimensions | Gold |
| 5 | Surrogate keys are unique | Gold |
| 6 | No orphan foreign keys in fact tables | Gold |
| 7 | Sales price totals reconcile with Silver order items | Gold |
| 8 | Payment totals reconcile with Silver payment records | Gold |
| 9 | Only one current customer version per `customer_unique_id` | Gold |
| 10 | No negative prices or freight values | Silver |

The validation queries are maintained in:

`tests/data_quality_checks.sql`

Each test is designed to return zero rows when its condition passes, except for the Bronze reconciliation test, which compares source and loaded record counts.

**Validation status:** Results must be checked against the final pipeline execution. Duplicate review IDs were identified during testing and require resolution using the latest `review_answer_timestamp` before Test 2 can be considered passed.

---

## 📊 Analytical Questions

The Gold layer is designed to answer eight business questions using the dimensional model.

The analytical queries are maintained in:

`sql/06_analytics_queries.sql`

| No. | Business question |
|---:|---|
| 1 | What are the monthly revenue and order-count trends for 2017–2018? |
| 2 | Which ten English product categories generate the highest revenue? |
| 3 | Which ten sellers generate the highest revenue, and what are their average review scores? |
| 4 | What percentage of orders are delivered late, grouped by customer state? |
| 5 | What are the average delivery days for seller-state to customer-state routes? |
| 6 | What is the revenue contribution of each payment type, and what are the average installments? |
| 7 | What percentage of customers make repeat purchases using `customer_unique_id`? |
| 8 | Does late delivery affect customer review scores? |

All analytical questions are intended to be answered from the Gold layer.

For seller-level review analysis, reviews must be associated with distinct order and seller combinations. Joining reviews directly to every order item can duplicate review scores and distort averages.

---

## 🛠️ Challenges and Solutions

Building the warehouse involved investigating data quality issues, understanding relationships between source tables and correcting the ETL execution order.

The following challenges were particularly important.

### 1. Product records not loading into Silver

**Problem:**

The Silver products transformation initially returned zero records.

**Investigation:**

The product transformation depended on a Lookup against the category translation data. The Lookup was running before the category translation data had been loaded.

**Solution:**

The execution order was corrected so that category translation was available before the product Lookup ran.

After correcting the order, `silver.products` loaded 32,328 records, with 623 records filtered from the original 32,951 product records.

**Lesson learned:**

ETL task execution order matters. A Lookup cannot successfully match against reference data that has not yet been loaded.

### 2. Geolocation data contained multiple records per ZIP prefix

**Problem:**

The original geolocation source contained multiple latitude and longitude observations for the same ZIP code prefix.

This would create duplicate geographic business keys and could multiply records when joining customers and sellers to geography.

**Solution:**

The Silver geolocation transformation aggregated records to the ZIP-prefix level, using average geographic coordinates and a representative city/state.

This produced a single geographic record per ZIP prefix in the Silver layer.

**Lesson learned:**

The source grain must be understood before using a dataset as a dimension. A dimension should have a consistent business key.

### 3. Review Records Contained Repeated Review IDs

**Problem:**

The source review data contained repeated `review_id` values. Initial validation identified 789 groups of repeated review IDs in the Silver table.

**Investigation:**

The review data was examined using `GROUP BY review_id` and `COUNT(*)`.

The Silver table contained 99,224 records and 98,410 distinct review IDs. Further investigation showed that each repeated review ID was associated with two different orders.

A second validation using both `review_id` and `order_id` returned zero duplicate combinations. A full-record duplicate check also returned zero duplicate groups.

**Resolution:**

No records were deleted because the repeated review IDs did not represent duplicate review/order records. All 99,224 records were retained to preserve the source data.

The duplicate validation was refined to check the combination of `review_id` and `order_id` rather than `review_id` alone.

**Final Result:**
- Repeated `review_id` groups: 789.
- Duplicate `review_id` and `order_id` combinations: 0.
- Exact duplicate record groups: 0.
- Total Silver review records retained: 99,224.

**Lesson Learned:**

A repeated identifier does not automatically indicate a duplicate record. Data quality checks must consider the appropriate business key and the relationships between records before removing data.
### 4. Review date conversion and malformed records

**Problem:**

Some review records produced date conversion errors during ingestion and transformation.

An investigation identified records with misaligned or invalid date values.

**Solution:**

Problematic records were separated from valid records and routed to the error-handling process rather than being silently discarded.

**Lesson learned:**

Data conversion failures should be investigated and recorded. Error routing provides traceability and helps protect the integrity of the valid dataset.

### 5. Geolocation and dimension row counts differed

**Problem:**

The number of records in the source and transformed geographic data did not remain the same.

**Investigation:**

The geolocation source contained repeated ZIP prefixes, while the Gold geography dimension was populated using the geographic keys needed by customer and seller records.

The source data also required correction of flat-file configuration and ZIP-prefix handling.

**Solution:**

The transformation and loading logic was reviewed, with attention to ZIP-prefix formatting and the geographic records required by the warehouse.

**Lesson learned:**

Row-count differences should be explained by the transformation's grain and business rules, rather than assumed to be data loss.

### 6. Surrogate key relationships in the Gold layer

**Problem:**

Creating dimension and fact tables was not sufficient to guarantee a working star schema. The fact tables also needed valid foreign-key references to the correct dimension records.

**Solution:**

Surrogate keys were created for the dimensions, and the fact loading logic used the corresponding dimension keys.

Unknown dimension records with key `-1` were included to provide a fallback for unmatched or unavailable dimension values.

Foreign-key validation was performed, and the unmatched-key checks returned zero rows during the validation run.

**Lesson learned:**

A star schema is not just a collection of tables. It requires correctly defined grains, surrogate keys and valid relationships.

### 7. Customer identity and historical tracking

**Problem:**

The source `customer_id` identifies a customer record associated with an order, rather than consistently identifying a unique person.

Using it as the only customer business key would make repeat-customer analysis unreliable.

**Solution:**

`customer_unique_id` was used as the customer business key.

Customer history was modelled using SCD Type 2, with city and state changes tracked through effective dates and an `is_current` flag.

**Lesson learned:**

Business keys must reflect the real-world entity being analysed. The correct customer identifier is essential for historical tracking and repeat-purchase analysis.

### 8. Duplicate fact records during repeated execution

**Problem:**

An ETL pipeline must not create duplicate fact records when it is executed again.

**Solution:**

The Gold fact loading approach uses truncation before reloading fact data, rather than blindly appending new records.

DDL and loading operations were designed with rerun behaviour in mind.

**Lesson learned:**

Re-runnability must be considered during development, not added as an afterthought.

---

## 💡 Design Decisions and Lessons Learned

### Separate fact tables

Sales, payments and reviews were separated because they represent different business processes and different levels of detail.

This prevents fan-out and double counting.

### Customer business key

`customer_unique_id` was selected instead of `customer_id` to represent the actual customer across multiple orders.

### Continuous date dimension

The date dimension was generated independently of source transactions so that reporting can include calendar dates without missing transaction dates.

### Unknown dimension members

The `-1` Unknown records provide a consistent way to handle missing or unmatched dimension information without leaving fact foreign keys NULL.

### SCD Type 2

Customer city and state changes are tracked historically instead of overwriting previous customer information.

### ETL execution order

Reference data must be loaded before dependent Lookup transformations. The product-category issue demonstrated why package and task dependencies must be planned carefully.

### Data quality before analytics

Analytical results are only reliable when the underlying grain, keys, transformations and reconciliation rules are correct.

This project reinforced the importance of investigating source data rather than assuming that every CSV is clean or perfectly structured.

---

## ▶️ How to Run the Project

### Prerequisites

- SQL Server 2019 or later.
- SQL Server Management Studio.
- Visual Studio 2022.
- SQL Server Integration Services Projects extension.
- Git.
- The nine Olist CSV source files.

### Setup

1. Clone or download the repository.
2. Download the Olist dataset from Kaggle.
3. Extract the nine CSV files into `data/raw/`.
4. Open the SSIS solution under `ssis/olist_dwh/` in Visual Studio.
5. Configure the project connection managers and source file paths for your local environment.
6. Confirm that SQL Server is available and the required permissions are configured.
7. Execute `00_master.dtsx` to initialise the database, audit structures and run the ETL pipeline.

### Expected execution sequence

```text
00_master.dtsx
       |
       v
01_bronze_load.dtsx
       |
       v
02_silver_transform.dtsx
       |
       v
03_gold_dimensions.dtsx
       |
       v
04_gold_facts.dtsx
```

### Validation after execution

After the pipeline completes:

1. Confirm that the Bronze tables contain the source records.
2. Confirm that the Silver tables contain the transformed records.
3. Confirm that the Gold dimensions and facts have been populated.
4. Review ETL audit and error records.
5. Execute `tests/data_quality_checks.sql`.
6. Execute `sql/06_analytics_queries.sql`.
7. Run the master package again and compare table counts to validate rerun behaviour.

The original source CSV files are excluded from GitHub because they can be downloaded from Kaggle.

---

## 📚 Project Deliverables

The repository is intended to contain the following deliverables:

| Deliverable | File or location |
|---|---|
| Project documentation | `README.md` |
| Architecture diagram | `docs/architecture.drawio` and `docs/architecture.png` |
| Star schema diagram | `docs/star_schema.drawio` and `docs/star_schema.png` |
| SSIS flow diagram | `docs/ssis_flow.drawio` and `docs/ssis_flow.png` |
| Data dictionary | `docs/data_dictionary.md` |
| Data lineage | `docs/data_lineage.md` |
| SQL scripts | `sql/` |
| SSIS solution and packages | `ssis/olist_dwh/` |
| Data quality tests | `tests/data_quality_checks.sql` |
| Original CSV files | `data/raw/` (excluded from Git) |

---

## 🚀 Conclusion

This project demonstrates the development of an end-to-end SQL Server data warehouse using SSIS and the Medallion Architecture.

It brings together raw data ingestion, data transformation, dimensional modelling, customer history tracking, ETL orchestration, auditability and analytical querying.

More importantly, the development process demonstrated that data engineering involves much more than moving data between systems.

Understanding data grain, investigating unexpected row counts, resolving transformation dependencies, maintaining referential integrity and validating business rules are all essential to building a reliable data warehouse.

The final objective is a repeatable, maintainable and trustworthy analytical platform that transforms the original Olist source data into meaningful business information.

**Technologies:** SQL Server · SSMS · SSIS · T-SQL · Visual Studio 2022 · draw.io · Mermaid · Git · GitHub