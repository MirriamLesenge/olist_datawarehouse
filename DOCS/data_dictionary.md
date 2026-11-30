# Olist E-Commerce Data Warehouse – Data Dictionary

## 1. Introduction

This data dictionary documents the tables and important columns used in the Olist E-Commerce Data Warehouse.

The warehouse follows the Medallion Architecture:

- Bronze – Raw source data.
- Silver – Cleaned and transformed data.
- Gold – Dimension and fact tables used for reporting and analytics.
- ETL – Audit, batch tracking and error-handling structures.

Database name: `olist_dwh`

## 2. Bronze Layer

The Bronze layer stores the original data from the nine Olist CSV files.

Raw source columns are stored as text to preserve the original values before transformation.

All Bronze tables also contain:

| Column | Description |
|---|---|
| dwh_load_ts | Date and time the record was loaded. |
| dwh_source_file | Name of the source CSV file. |
| dwh_batch_id | Identifier of the ETL batch that loaded the record. |

### 2.1 bronze.olist_customers

Stores raw customer information.

| Column | Description |
|---|---|
| customer_id | Customer identifier used in an order. |
| customer_unique_id | Unique customer business identifier. |
| customer_zip_code_prefix | Customer ZIP code prefix. |
| customer_city | Customer city. |
| customer_state | Customer state. |

### 2.2 bronze.olist_geolocation

Stores raw geographic information.

| Column | Description |
|---|---|
| geolocation_zip_code_prefix | ZIP code prefix. |
| geolocation_lat | Latitude coordinate. |
| geolocation_lng | Longitude coordinate. |
| geolocation_city | City associated with the ZIP code. |
| geolocation_state | State associated with the ZIP code. |

### 2.3 bronze.olist_order_items

Stores raw order item information.

| Column | Description |
|---|---|
| order_id | Identifier of the order. |
| order_item_id | Item number within the order. |
| product_id | Identifier of the purchased product. |
| seller_id | Identifier of the seller. |
| shipping_limit_date | Seller shipping deadline. |
| price | Item selling price. |
| freight_value | Shipping cost for the item. |

### 2.4 bronze.olist_order_payments

Stores raw payment information.

| Column | Description |
|---|---|
| order_id | Identifier of the order. |
| payment_sequential | Sequential number of the payment. |
| payment_type | Payment method used. |
| payment_installments | Number of payment instalments. |
| payment_value | Payment amount. |

### 2.5 bronze.olist_order_reviews

Stores raw customer review information.

| Column | Description |
|---|---|
| review_id | Identifier of the review. |
| order_id | Identifier of the reviewed order. |
| review_score | Customer review score. |
| review_comment_title | Review title. |
| review_comment_message | Review message. |
| review_creation_date | Date the review was created. |
| review_answer_timestamp | Date and time the review was answered. |

### 2.6 bronze.olist_orders

Stores raw order information.

| Column | Description |
|---|---|
| order_id | Unique order identifier. |
| customer_id | Customer associated with the order. |
| order_status | Current order status in the source data. |
| order_purchase_timestamp | Date and time the order was purchased. |
| order_approved_at | Date and time the order was approved. |
| order_delivered_carrier_date | Date and time the order was handed to the carrier. |
| order_delivered_customer_date | Date and time the order was delivered to the customer. |
| order_estimated_delivery_date | Estimated delivery date. |

### 2.7 bronze.olist_products

Stores raw product information.

| Column | Description |
|---|---|
| product_id | Unique product identifier. |
| product_category_name | Product category in Portuguese. |
| product_name_lenght | Length of the product name. |
| product_description_lenght | Length of the product description. |
| product_photos_qty | Number of product photographs. |
| product_weight_g | Product weight in grams. |
| product_length_cm | Product length in centimetres. |
| product_height_cm | Product height in centimetres. |
| product_width_cm | Product width in centimetres. |

### 2.8 bronze.olist_sellers

Stores raw seller information.

| Column | Description |
|---|---|
| seller_id | Unique seller identifier. |
| seller_zip_code_prefix | Seller ZIP code prefix. |
| seller_city | Seller city. |
| seller_state | Seller state. |

### 2.9 bronze.product_category_name_translation

Stores the original product category names and their English translations.

| Column | Description |
|---|---|
| product_category_name | Original Portuguese product category. |
| product_category_name_english | English translation of the category. |

## 3. Silver Layer

The Silver layer contains cleaned, standardised and typed data.

| Table | Description |
|---|---|
| silver.customers | Cleaned customer records. |
| silver.geolocation | Aggregated geographic records, with one record per ZIP code prefix. |
| silver.order_items | Cleaned order item records. |
| silver.order_payments | Cleaned payment records. |
| silver.order_reviews | Cleaned customer review records. |
| silver.orders | Cleaned order and delivery information. |
| silver.products | Cleaned product information. |
| silver.sellers | Cleaned seller information. |
| silver.category_translation | English product category translations. |

### 3.1 Important Silver columns

| Table | Column | Description |
|---|---|---|
| silver.customers | customer_id | Customer identifier. |
| silver.customers | customer_unique_id | Unique customer business identifier. |
| silver.customers | customer_zip_code_prefix | Customer ZIP code prefix. |
| silver.customers | customer_city | Customer city. |
| silver.customers | customer_state | Customer state. |
| silver.geolocation | zip_code_prefix | Unique ZIP code prefix. |
| silver.geolocation | city | Geographic city. |
| silver.geolocation | state | Geographic state. |
| silver.geolocation | latitude | Average latitude for the ZIP code prefix. |
| silver.geolocation | longitude | Average longitude for the ZIP code prefix. |
| silver.order_items | order_id | Order identifier. |
| silver.order_items | order_item_id | Order item number. |
| silver.order_items | product_id | Product identifier. |
| silver.order_items | seller_id | Seller identifier. |
| silver.order_items | shipping_limit_date | Shipping deadline. |
| silver.order_items | price | Item selling price. |
| silver.order_items | freight_value | Shipping cost. |
| silver.order_items | total_item_value | Combined item price and freight value. |
| silver.order_payments | order_id | Order identifier. |
| silver.order_payments | payment_sequential | Payment sequence number. |
| silver.order_payments | payment_type | Payment method. |
| silver.order_payments | payment_installments | Number of instalments. |
| silver.order_payments | payment_value | Payment amount. |
| silver.order_reviews | review_id | Review identifier. |
| silver.order_reviews | order_id | Reviewed order identifier. |
| silver.order_reviews | review_score | Customer rating. |
| silver.order_reviews | review_comment_title | Review title. |
| silver.order_reviews | review_comment_message | Review message. |
| silver.order_reviews | review_creation_date | Review creation date. |
| silver.order_reviews | review_answer_timestamp | Review answer date and time. |
| silver.orders | order_id | Unique order identifier. |
| silver.orders | customer_id | Customer associated with the order. |
| silver.orders | order_status | Order status. |
| silver.orders | order_purchase_timestamp | Purchase date and time. |
| silver.orders | order_approved_at | Approval date and time. |
| silver.orders | order_delivered_carrier_date | Carrier handover date and time. |
| silver.orders | order_delivered_customer_date | Customer delivery date and time. |
| silver.orders | order_estimated_delivery_date | Estimated delivery date. |
| silver.orders | is_delivered | Indicates whether the order was delivered. |
| silver.products | product_id | Unique product identifier. |
| silver.products | product_category_name | Portuguese product category. |
| silver.products | product_name_length | Product name length. |
| silver.products | product_description_length | Product description length. |
| silver.products | product_photos_qty | Number of product photographs. |
| silver.products | product_weight_g | Product weight in grams. |
| silver.products | product_length_cm | Product length in centimetres. |
| silver.products | product_height_cm | Product height in centimetres. |
| silver.products | product_width_cm | Product width in centimetres. |
| silver.sellers | seller_id | Unique seller identifier. |
| silver.sellers | seller_zip_code_prefix | Seller ZIP code prefix. |
| silver.sellers | seller_city | Seller city. |
| silver.sellers | seller_state | Seller state. |
| silver.category_translation | product_category_name | Portuguese product category. |
| silver.category_translation | product_category_name_english | English product category. |

Silver tables also contain ETL load metadata where defined, including `dwh_load_ts` and `dwh_source_file`.

## 4. Gold Layer – Dimension Tables

The Gold layer uses a dimensional model consisting of seven dimensions and three fact tables.

### 4.1 gold.dim_customer

Stores customer information and maintains historical customer changes using Slowly Changing Dimension Type 2.

| Column | Data type | Description |
|---|---|---|
| customer_key | INT | Customer surrogate key and primary key. |
| customer_unique_id | NVARCHAR | Unique customer business key. |
| customer_id | NVARCHAR | Customer source identifier. |
| geography_key | INT | Foreign key to dim_geography. |
| customer_city | NVARCHAR | Customer city. |
| customer_state | NVARCHAR | Customer state. |
| valid_from | DATETIME2 | Start of the customer record's validity. |
| valid_to | DATETIME2 | End of the customer record's validity. |
| is_current | BIT | Indicates whether the record is current. |

### 4.2 gold.dim_product

Stores product details and translated category descriptions.

| Column | Data type | Description |
|---|---|---|
| product_key | INT | Product surrogate key and primary key. |
| product_id | NVARCHAR | Product business identifier. |
| product_category_name | NVARCHAR | Original Portuguese category. |
| product_category_name_english | NVARCHAR | English category description. |
| product_name_length | INT | Product name length. |
| product_description_length | INT | Product description length. |
| product_photos_qty | INT | Number of product photographs. |
| product_weight_g | INT | Product weight in grams. |
| product_length_cm | INT | Product length. |
| product_height_cm | INT | Product height. |
| product_width_cm | INT | Product width. |

### 4.3 gold.dim_seller

Stores seller details and geographic references.

| Column | Data type | Description |
|---|---|---|
| seller_key | INT | Seller surrogate key and primary key. |
| seller_id | NVARCHAR | Seller business identifier. |
| geography_key | INT | Foreign key to dim_geography. |
| seller_zip_code_prefix | NVARCHAR | Seller ZIP code prefix. |
| seller_city | NVARCHAR | Seller city. |
| seller_state | NVARCHAR | Seller state. |

### 4.4 gold.dim_geography

Stores geographic information used to identify customer and seller locations.

| Column | Data type | Description |
|---|---|---|
| geography_key | INT | Geography surrogate key and primary key. |
| zip_code_prefix | NVARCHAR | ZIP code prefix. |
| city | NVARCHAR | City name. |
| state | NVARCHAR | State abbreviation. |
| latitude | DECIMAL | Average latitude. |
| longitude | DECIMAL | Average longitude. |

### 4.5 gold.dim_date

Provides a continuous calendar dimension for time-based analysis.

| Column | Data type | Description |
|---|---|---|
| date_key | INT | Date surrogate key and primary key. |
| full_date | DATE | Complete calendar date. |
| calendar_year | INT | Calendar year. |
| calendar_quarter | INT | Calendar quarter. |
| month_number | INT | Month number. |
| month_name | NVARCHAR | Month name. |
| day_number | INT | Day number. |
| day_name | NVARCHAR | Day name. |

The date dimension covers 2016-01-01 to 2019-12-31 and includes an Unknown member with key -1.

### 4.6 gold.dim_order_status

Stores order status descriptions.

| Column | Data type | Description |
|---|---|---|
| order_status_key | INT | Order status surrogate key and primary key. |
| order_status | NVARCHAR | Order status description. |

### 4.7 gold.dim_payment

Stores payment method descriptions.

| Column | Data type | Description |
|---|---|---|
| payment_type_key | INT | Payment type surrogate key and primary key. |
| payment_type | NVARCHAR | Payment method description. |

## 5. Gold Layer – Fact Tables

### 5.1 gold.fact_sales

**Grain:** One row per order item.

Stores sales transactions and delivery performance measures.

| Column | Data type | Description |
|---|---|---|
| sales_key | BIGINT | Sales fact surrogate key. |
| order_id | NVARCHAR | Order identifier. |
| order_item_id | INT | Item number within the order. |
| customer_key | INT | Customer dimension foreign key. |
| product_key | INT | Product dimension foreign key. |
| seller_key | INT | Seller dimension foreign key. |
| order_status_key | INT | Order status dimension foreign key. |
| purchase_date_key | INT | Purchase date foreign key. |
| approved_date_key | INT | Approval date foreign key. |
| delivered_carrier_date_key | INT | Carrier delivery date foreign key. |
| delivered_customer_date_key | INT | Customer delivery date foreign key. |
| estimated_delivery_date_key | INT | Estimated delivery date foreign key. |
| price | DECIMAL | Item selling price. |
| freight_value | DECIMAL | Freight cost. |
| dwh_load_ts | DATETIME2 | Fact record load timestamp. |
| shipping_limit_date | DATETIME2 | Seller shipping deadline. |
| days_to_deliver | INT | Number of days between purchase and customer delivery. |
| delivery_delay_days | INT | Difference between estimated and actual delivery dates. |
| is_late | BIT | Indicates whether the order was delivered late. |

### 5.2 gold.fact_payments

**Grain:** One row per payment line.

Stores payment transaction details.

| Column | Data type | Description |
|---|---|---|
| payment_key | BIGINT | Payment fact surrogate key. |
| order_id | NVARCHAR | Order identifier. |
| payment_sequential | INT | Payment sequence number. |
| customer_key | INT | Customer dimension foreign key. |
| payment_type_key | INT | Payment dimension foreign key. |
| purchase_date_key | INT | Purchase date foreign key. |
| payment_installments | INT | Number of payment instalments. |
| payment_value | DECIMAL | Payment amount. |
| dwh_load_ts | DATETIME2 | Fact record load timestamp. |

### 5.3 gold.fact_reviews

**Grain:** One row per review.

Stores customer review scores and review dates.

| Column | Data type | Description |
|---|---|---|
| review_key | BIGINT | Review fact surrogate key. |
| review_id | NVARCHAR | Review identifier. |
| order_id | NVARCHAR | Reviewed order identifier. |
| customer_key | INT | Customer dimension foreign key. |
| review_date_key | INT | Review creation date foreign key. |
| answer_date_key | INT | Review answer date foreign key. |
| review_score | INT | Customer review score. |
| review_comment_title | NVARCHAR | Review title. |
| review_comment_message | NVARCHAR | Review message. |
| dwh_load_ts | DATETIME2 | Fact record load timestamp. |

## 6. Unknown Dimension Members

All dimension tables use the surrogate key value `-1` to represent an Unknown member.

This ensures that fact records can still be loaded when a matching dimension record cannot be identified.

The Unknown member supports referential integrity and prevents missing dimension references.

## 7. ETL and Audit Structures

The ETL schema supports pipeline monitoring, batch tracking and error handling.

| Structure | Purpose |
|---|---|
| etl.batch_log | Tracks ETL batch execution information, where implemented. |
| etl.error_rows | Stores invalid or rejected records and error details. |
| ETL load metadata | Records load timestamps, source files and batch identifiers. |

## 8. Key Relationships

The following relationships connect the Gold fact and dimension tables:

| Fact table | Dimension table | Relationship |
|---|---|---|
| fact_sales | dim_customer | customer_key |
| fact_sales | dim_product | product_key |
| fact_sales | dim_seller | seller_key |
| fact_sales | dim_order_status | order_status_key |
| fact_sales | dim_date | Five date role-playing keys |
| fact_payments | dim_customer | customer_key |
| fact_payments | dim_payment | payment_type_key |
| fact_payments | dim_date | purchase_date_key |
| fact_reviews | dim_customer | customer_key |
| fact_reviews | dim_date | review_date_key and answer_date_key |
| dim_customer | dim_geography | geography_key |
| dim_seller | dim_geography | geography_key |

## 9. Conclusion

This data dictionary provides a reference for understanding the structure and purpose of the Olist E-Commerce Data Warehouse.

It documents the source data, transformed Silver tables, Gold dimensions, Gold facts, surrogate keys, business keys and relationships used throughout the ETL pipeline.