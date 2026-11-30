--1 bronze.olist_customers

IF NOT EXISTS
(
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_SCHEMA = 'bronze'
      AND TABLE_NAME = 'olist_customers'
)
BEGIN

    CREATE TABLE bronze.olist_customers
    (
        customer_id NVARCHAR(100),
        customer_unique_id NVARCHAR(100),
        customer_zip_code_prefix NVARCHAR(100),
        customer_city NVARCHAR(255),
        customer_state NVARCHAR(50),
        dwh_load_ts DATETIME2,
        dwh_source_file NVARCHAR(260),
        dwh_batch_id INT
    );

END;

--2 bronze.olist_orders

IF NOT EXISTS
(
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_SCHEMA = 'bronze'
      AND TABLE_NAME = 'olist_orders'
)
BEGIN

    CREATE TABLE bronze.olist_orders
    (
        order_id NVARCHAR(100),
        customer_id NVARCHAR(100),
        order_status NVARCHAR(100),
        order_purchase_timestamp NVARCHAR(100),
        order_approved_at NVARCHAR(100),
        order_delivered_carrier_date NVARCHAR(100),
        order_delivered_customer_date NVARCHAR(100),
        order_estimated_delivery_date NVARCHAR(100),

        dwh_load_ts DATETIME2,
        dwh_source_file NVARCHAR(260),
        dwh_batch_id INT
    );

END;

--3 bronze.olist_order_items

IF NOT EXISTS
(
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_SCHEMA = 'bronze'
      AND TABLE_NAME = 'olist_order_items'
)
BEGIN

    CREATE TABLE bronze.olist_order_items
    (
        order_id NVARCHAR(100),
        order_item_id NVARCHAR(100),
        product_id NVARCHAR(100),
        seller_id NVARCHAR(100),
        shipping_limit_date NVARCHAR(100),
        price NVARCHAR(100),
        freight_value NVARCHAR(100),

        dwh_load_ts DATETIME2,
        dwh_source_file NVARCHAR(260),
        dwh_batch_id INT
    );

END;

--4 bronze.olist_order_payments

IF NOT EXISTS
(
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_SCHEMA = 'bronze'
      AND TABLE_NAME = 'olist_order_payments'
)
BEGIN

    CREATE TABLE bronze.olist_order_payments
    (
        order_id NVARCHAR(100),
        payment_sequential NVARCHAR(100),
        payment_type NVARCHAR(100),
        payment_installments NVARCHAR(100),
        payment_value NVARCHAR(100),

        dwh_load_ts DATETIME2,
        dwh_source_file NVARCHAR(260),
        dwh_batch_id INT
    );

END;

--5 bronze.olist_order_reviews

IF NOT EXISTS
(
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_SCHEMA = 'bronze'
      AND TABLE_NAME = 'olist_order_reviews'
)
BEGIN

    CREATE TABLE bronze.olist_order_reviews
    (
        review_id NVARCHAR(100),
        order_id NVARCHAR(100),
        review_score NVARCHAR(100),
        review_comment_title NVARCHAR(1000),
        review_comment_message NVARCHAR(MAX),
        review_creation_date NVARCHAR(100),
        review_answer_timestamp NVARCHAR(100),

        dwh_load_ts DATETIME2,
        dwh_source_file NVARCHAR(260),
        dwh_batch_id INT
    );

END;

--6 bronze.olist_products

IF NOT EXISTS
(
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_SCHEMA = 'bronze'
      AND TABLE_NAME = 'olist_products'
)
BEGIN

    CREATE TABLE bronze.olist_products
    (
        product_id NVARCHAR(100),
        product_category_name NVARCHAR(255),
        product_name_lenght NVARCHAR(100),
        product_description_lenght NVARCHAR(100),
        product_photos_qty NVARCHAR(100),
        product_weight_g NVARCHAR(100),
        product_length_cm NVARCHAR(100),
        product_height_cm NVARCHAR(100),
        product_width_cm NVARCHAR(100),

        dwh_load_ts DATETIME2,
        dwh_source_file NVARCHAR(260),
        dwh_batch_id INT
    );

END;

--7 bronze.olist_sellers

IF NOT EXISTS
(
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_SCHEMA = 'bronze'
      AND TABLE_NAME = 'olist_sellers'
)
BEGIN

    CREATE TABLE bronze.olist_sellers
    (
        seller_id NVARCHAR(100),
        seller_zip_code_prefix NVARCHAR(100),
        seller_city NVARCHAR(255),
        seller_state NVARCHAR(50),

        dwh_load_ts DATETIME2,
        dwh_source_file NVARCHAR(260),
        dwh_batch_id INT
    );

END;


        dwh_source_file NVARCHAR(260),
        dwh_batch_id INT
    );

END;



--8 bronze.olist_geolocation

IF NOT EXISTS
(
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_SCHEMA = 'bronze'
      AND TABLE_NAME = 'olist_geolocation'
)
BEGIN

    CREATE TABLE bronze.olist_geolocation
    (
        geolocation_zip_code_prefix NVARCHAR(100),
        geolocation_lat NVARCHAR(100),
        geolocation_lng NVARCHAR(100),
        geolocation_city NVARCHAR(255),
        geolocation_state NVARCHAR(50),

        dwh_load_ts DATETIME2,
        dwh_source_file NVARCHAR(260),
        dwh_batch_id INT
    );

END;


--9 bronze.product_category_translation


IF NOT EXISTS
(
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_SCHEMA = 'bronze'
      AND TABLE_NAME = 'product_category_translation'
)
BEGIN

    CREATE TABLE bronze.product_category_translation
    (
        product_category_name NVARCHAR(255),
        product_category_name_english NVARCHAR(255),

        dwh_load_ts DATETIME2,
        dwh_source_file NVARCHAR(260),
        dwh_batch_id INT
    );

END;

