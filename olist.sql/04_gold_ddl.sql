-- 1 gold.dim_date

IF NOT EXISTS (
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_SCHEMA = 'gold'
      AND TABLE_NAME = 'dim_date'
)
BEGIN
    CREATE TABLE gold.dim_date
    (
        date_key INT IDENTITY(1,1) NOT NULL,
        full_date DATE NOT NULL,
        calendar_year INT,
        calendar_quarter INT,
        month_number INT,
        month_name NVARCHAR(20),
        day_number INT,
        day_name NVARCHAR(20),

        CONSTRAINT PK_dim_date PRIMARY KEY (date_key),
        CONSTRAINT UQ_dim_date_full_date UNIQUE (full_date)
    );
END;

--2 gold.dim_geography

IF NOT EXISTS (
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_SCHEMA = 'gold'
      AND TABLE_NAME = 'dim_geography'
)
BEGIN
    CREATE TABLE gold.dim_geography
    (
        geography_key INT IDENTITY(1,1) NOT NULL,
        zip_code_prefix NVARCHAR(5) NOT NULL,
        city NVARCHAR(100),
        state NVARCHAR(2),
        latitude DECIMAL(18,8),
        longitude DECIMAL(18,8),

        CONSTRAINT PK_dim_geography
            PRIMARY KEY (geography_key)
    );
END;


--3 gold.dim_customer

IF NOT EXISTS (
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_SCHEMA = 'gold'
      AND TABLE_NAME = 'dim_customer'
)
BEGIN
    CREATE TABLE gold.dim_customer
    (
        customer_key INT IDENTITY(1,1) NOT NULL,
        customer_unique_id NVARCHAR(100) NOT NULL,
        customer_id NVARCHAR(100),
        geography_key INT NOT NULL,
        customer_city NVARCHAR(100),
        customer_state NVARCHAR(2),
        valid_from DATETIME2 NOT NULL,
        valid_to DATETIME2 NULL,
        is_current BIT NOT NULL,

        CONSTRAINT PK_dim_customer
            PRIMARY KEY (customer_key),

        CONSTRAINT FK_dim_customer_dim_geography
            FOREIGN KEY (geography_key)
            REFERENCES gold.dim_geography(geography_key)
    );


--4 gold.dim_product

    IF NOT EXISTS
(
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_SCHEMA = 'gold'
      AND TABLE_NAME = 'dim_product'
)
BEGIN
    CREATE TABLE gold.dim_product
    (
        product_key INT IDENTITY(1,1) NOT NULL,
        product_id NVARCHAR(100) NOT NULL,
        product_category_name NVARCHAR(100),
        product_category_name_english NVARCHAR(100),
        product_name_length INT,
        product_description_length INT,
        product_photos_qty INT,
        product_weight_g INT,
        product_length_cm INT,
        product_height_cm INT,
        product_width_cm INT,

        CONSTRAINT PK_dim_product
            PRIMARY KEY (product_key)
    );
END;


/* Insert Unknown Product Member */

IF NOT EXISTS
(
    SELECT 1
    FROM gold.dim_product
    WHERE product_key = -1
)
BEGIN
    SET IDENTITY_INSERT gold.dim_product ON;

    INSERT INTO gold.dim_product
    (
        product_key,
        product_id,
        product_category_name,
        product_category_name_english,
        product_name_length,
        product_description_length,
        product_photos_qty,
        product_weight_g,
        product_length_cm,
        product_height_cm,
        product_width_cm
    )
    VALUES
    (
        -1,
        'UNKNOWN',
        'Unknown',
        'Unknown',
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL
    );

    SET IDENTITY_INSERT gold.dim_product OFF;
END;


--5 gold.dim_seller

IF NOT EXISTS (
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_SCHEMA = 'gold'
      AND TABLE_NAME = 'dim_seller'
)
BEGIN
    CREATE TABLE gold.dim_seller
    (
        seller_key INT IDENTITY(1,1) NOT NULL,
        seller_id NVARCHAR(100) NOT NULL,
        geography_key INT NOT NULL,
        seller_zip_code_prefix NVARCHAR(5),
        seller_city NVARCHAR(100),
        seller_state NVARCHAR(2),

        CONSTRAINT PK_dim_seller
            PRIMARY KEY (seller_key),

        CONSTRAINT FK_dim_seller_dim_geography
            FOREIGN KEY (geography_key)
            REFERENCES gold.dim_geography(geography_key)
    );
END;


--6 gold.dim_order_status

IF NOT EXISTS (
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_SCHEMA = 'gold'
      AND TABLE_NAME = 'dim_order_status'
)
BEGIN
    CREATE TABLE gold.dim_order_status
    (
        order_status_key INT IDENTITY(1,1) NOT NULL,
        order_status NVARCHAR(50) NOT NULL,

        CONSTRAINT PK_dim_order_status
            PRIMARY KEY (order_status_key)
    );
END;


--7 gold.dim_payment_type

IF NOT EXISTS (
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_SCHEMA = 'gold'
      AND TABLE_NAME = 'dim_payment_type'
)
BEGIN
    CREATE TABLE gold.dim_payment_type
    (
        payment_type_key INT IDENTITY(1,1) NOT NULL,
        payment_type NVARCHAR(50) NOT NULL,

        CONSTRAINT PK_dim_payment_type
            PRIMARY KEY (payment_type_key)
    );
END;




-- 8 gold.fact_reviews

IF NOT EXISTS (
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_SCHEMA = 'gold'
      AND TABLE_NAME = 'fact_reviews'
)
BEGIN
    CREATE TABLE gold.fact_reviews
    (
        review_key BIGINT IDENTITY(1,1) PRIMARY KEY,
        review_id NVARCHAR(50),
        order_id NVARCHAR(50) NOT NULL,

        customer_key INT,
        review_date_key INT,
        answer_date_key INT,

        review_score INT,
        review_comment_title NVARCHAR(500),
        review_comment_message NVARCHAR(MAX),

        dwh_load_ts DATETIME2 DEFAULT SYSDATETIME(),

        CONSTRAINT FK_fact_reviews_dim_customer
            FOREIGN KEY (customer_key)
            REFERENCES gold.dim_customer(customer_key),

        CONSTRAINT FK_fact_reviews_review_date
            FOREIGN KEY (review_date_key)
            REFERENCES gold.dim_date(date_key),

        CONSTRAINT FK_fact_reviews_answer_date
            FOREIGN KEY (answer_date_key)
            REFERENCES gold.dim_date(date_key)
    );
END;


--9 gold.fact_payments 

IF NOT EXISTS (
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_SCHEMA = 'gold'
      AND TABLE_NAME = 'fact_payments'
)
BEGIN
    CREATE TABLE gold.fact_payments
    (
        payment_key BIGINT IDENTITY(1,1) PRIMARY KEY,
        order_id NVARCHAR(50) NOT NULL,
        payment_sequential INT,

        customer_key INT,
        payment_type_key INT,
        purchase_date_key INT,

        payment_installments INT,
        payment_value DECIMAL(18,2),

        dwh_load_ts DATETIME2 DEFAULT SYSDATETIME(),

        CONSTRAINT FK_fact_payments_dim_customer
            FOREIGN KEY (customer_key)
            REFERENCES gold.dim_customer(customer_key),

        CONSTRAINT FK_fact_payments_dim_payment_type
            FOREIGN KEY (payment_type_key)
            REFERENCES gold.dim_payment_type(payment_type_key),

        CONSTRAINT FK_fact_payments_dim_date
            FOREIGN KEY (purchase_date_key)
            REFERENCES gold.dim_date(date_key)
    );
END;


-- 10 gold.fact_sales

IF NOT EXISTS (
    SELECT 1
    FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_SCHEMA = 'gold'
      AND TABLE_NAME = 'fact_sales'
)
BEGIN
    CREATE TABLE gold.fact_sales
    (
        sales_key BIGINT IDENTITY(1,1) PRIMARY KEY,
        order_id NVARCHAR(50) NOT NULL,
        order_item_id INT NOT NULL,

        customer_key INT,
        product_key INT,
        seller_key INT,
        order_status_key INT,

        purchase_date_key INT,
        approved_date_key INT,
        delivered_carrier_date_key INT,
        delivered_customer_date_key INT,
        estimated_delivery_date_key INT,

        price DECIMAL(18,2),
        freight_value DECIMAL(18,2),
        days_to_deliver INT NULL,
        delivery_delay_days INT NULL,
        is_late BIT NULL,

        dwh_load_ts DATETIME2 DEFAULT SYSDATETIME(),

        CONSTRAINT FK_fact_sales_dim_customer
            FOREIGN KEY (customer_key)
            REFERENCES gold.dim_customer(customer_key),

        CONSTRAINT FK_fact_sales_dim_product
            FOREIGN KEY (product_key)
            REFERENCES gold.dim_product(product_key),

        CONSTRAINT FK_fact_sales_dim_seller
            FOREIGN KEY (seller_key)
            REFERENCES gold.dim_seller(seller_key),

        CONSTRAINT FK_fact_sales_dim_order_status
            FOREIGN KEY (order_status_key)
            REFERENCES gold.dim_order_status(order_status_key),