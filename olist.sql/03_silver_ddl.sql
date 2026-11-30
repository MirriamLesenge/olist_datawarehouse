--1 silver.customers


IF NOT EXISTS
(
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_SCHEMA = 'silver'
      AND TABLE_NAME = 'customers'
)
BEGIN
    CREATE TABLE silver.customers
    (
        customer_id NVARCHAR(100),
        customer_unique_id NVARCHAR(100),
        customer_zip_code_prefix NVARCHAR(5),
        customer_city NVARCHAR(100),
        customer_state NVARCHAR(2),
        dwh_load_ts DATETIME2
    );
END;


--2 silver.orders

IF NOT EXISTS
(
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_SCHEMA = 'silver'
      AND TABLE_NAME = 'orders'
)
BEGIN
    CREATE TABLE silver.orders
    (
        order_id NVARCHAR(100),
        customer_id NVARCHAR(100),
        order_status NVARCHAR(50),
        order_purchase_timestamp DATETIME2,
        order_approved_at DATETIME2,
        order_delivered_carrier_date DATETIME2,
        order_delivered_customer_date DATETIME2,
        order_estimated_delivery_date DATETIME2,
        is_delivered BIT,
        dwh_load_ts DATETIME2
    );
END;


--3 silver.order_items

IF NOT EXISTS
(
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_SCHEMA = 'silver'
      AND TABLE_NAME = 'order_items'
)
BEGIN
    CREATE TABLE silver.order_items
    (
        order_id NVARCHAR(100),
        order_item_id INT,
        product_id NVARCHAR(100),
        seller_id NVARCHAR(100),
        shipping_limit_date DATETIME2,
        price DECIMAL(10,2),
        freight_value DECIMAL(10,2),
        total_item_value AS (price + freight_value),
        dwh_load_ts DATETIME2
    );
END;

--4 silver.order_payments

IF NOT EXISTS
(
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_SCHEMA = 'silver'
      AND TABLE_NAME = 'order_payments'
)
BEGIN
    CREATE TABLE silver.order_payments
    (
        order_id NVARCHAR(100),
        payment_sequential INT,
        payment_type NVARCHAR(50),
        payment_installments INT,
        payment_value DECIMAL(10,2),
        dwh_load_ts DATETIME2
    );
END;


--5 silver.products

IF NOT EXISTS
(
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_SCHEMA = 'silver'
      AND TABLE_NAME = 'products'
)
BEGIN
    CREATE TABLE silver.products
    (
        product_id NVARCHAR(100),
        product_category_name NVARCHAR(100),
        product_name_length INT,
        product_description_length INT,
        product_photos_qty INT,
        product_weight_g INT,
        product_length_cm INT,
        product_height_cm INT,
        product_width_cm INT,
        dwh_load_ts DATETIME2
    );
END;

--6 silver.sellers

IF NOT EXISTS
(
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_SCHEMA = 'silver'
      AND TABLE_NAME = 'sellers'
)
BEGIN
    CREATE TABLE silver.sellers
    (
        seller_id NVARCHAR(100),
        seller_zip_code_prefix NVARCHAR(5),
        seller_city NVARCHAR(100),
        seller_state NVARCHAR(2),
        dwh_load_ts DATETIME2
    );
END;


--7 silver.geolocation

IF NOT EXISTS
(
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_SCHEMA = 'silver'
      AND TABLE_NAME = 'geolocation'
)
BEGIN
    CREATE TABLE silver.geolocation
    (
        zip_code_prefix NVARCHAR(5),
        city NVARCHAR(100),
        state NVARCHAR(2),
        latitude DECIMAL(18,8),
        longitude DECIMAL(18,8),
        dwh_load_ts DATETIME2
    );
END;


--8 silver.category_translation

IF NOT EXISTS
(
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_SCHEMA = 'silver'
      AND TABLE_NAME = 'category_translation'
)
BEGIN
    CREATE TABLE silver.category_translation
    (
        product_category_name NVARCHAR(100),
        product_category_name_english NVARCHAR(100),
        dwh_load_ts DATETIME2
    );
END;


--9 silver.order_reviews

IF NOT EXISTS
(
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_SCHEMA = 'silver'
      AND TABLE_NAME = 'order_reviews'
)
BEGIN
    CREATE TABLE silver.order_reviews
    (
        review_id NVARCHAR(100),
        order_id NVARCHAR(100),
        review_score TINYINT,
        review_comment_title NVARCHAR(1000),
        review_comment_message NVARCHAR(MAX),
        review_creation_date DATETIME2,
        review_answer_timestamp DATETIME2,
        dwh_load_ts DATETIME2,
        dwh_source_file NVARCHAR(255)
    );
END;



