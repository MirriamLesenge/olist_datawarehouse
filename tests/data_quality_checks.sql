
USE olist_dwh;
GO

-- TEST 1: Bronze row counts

SELECT 'olist_customers' AS table_name,
       COUNT(*) AS bronze_row_count
FROM bronze.olist_customers

UNION ALL

SELECT 'olist_geolocation', COUNT(*)
FROM bronze.olist_geolocation

UNION ALL

SELECT 'olist_order_items', COUNT(*)
FROM bronze.olist_order_items

UNION ALL

SELECT 'olist_order_payments', COUNT(*)
FROM bronze.olist_order_payments

UNION ALL

SELECT 'olist_order_reviews', COUNT(*)
FROM bronze.olist_order_reviews

UNION ALL

SELECT 'olist_orders', COUNT(*)
FROM bronze.olist_orders

UNION ALL

SELECT 'olist_products', COUNT(*)
FROM bronze.olist_products

UNION ALL

SELECT 'olist_sellers', COUNT(*)
FROM bronze.olist_sellers

UNION ALL

SELECT 'product_category_name', COUNT(*)
FROM bronze.product_category_translation;



-- TEST 2: No duplicate review IDs

SELECT
    review_id,
    order_id,
    COUNT(*) AS occurrences
FROM silver.order_reviews
GROUP BY
    review_id,
    order_id
HAVING COUNT(*) > 1;


-- TEST 3: One row per ZIP code

SELECT
    zip_code_prefix,
    COUNT(*) AS duplicate_count
FROM silver.geolocation
GROUP BY zip_code_prefix
HAVING COUNT(*) > 1;


-- TEST 4: No NULL business keys in dimensions

SELECT 'dim_customer' AS table_name
WHERE EXISTS (
    SELECT 1
    FROM gold.dim_customer
    WHERE customer_key <> -1
      AND customer_unique_id IS NULL
)

UNION ALL

SELECT 'dim_product'
WHERE EXISTS (
    SELECT 1
    FROM gold.dim_product
    WHERE product_key <> -1
      AND product_id IS NULL
)

UNION ALL

SELECT 'dim_seller'
WHERE EXISTS (
    SELECT 1
    FROM gold.dim_seller
    WHERE seller_key <> -1
      AND seller_id IS NULL
)

UNION ALL

SELECT 'dim_geography'
WHERE EXISTS (
    SELECT 1
    FROM gold.dim_geography
    WHERE geography_key <> -1
      AND zip_code_prefix IS NULL
)

UNION ALL

SELECT 'dim_order_status'
WHERE EXISTS (
    SELECT 1
    FROM gold.dim_order_status
    WHERE order_status_key <> -1
      AND order_status IS NULL
)

UNION ALL

SELECT 'dim_payment'
WHERE EXISTS (
    SELECT 1
    FROM gold.dim_payment_type
    WHERE payment_type_key <> -1
      AND payment_type IS NULL
)

UNION ALL

SELECT 'dim_date'
WHERE EXISTS (
    SELECT 1
    FROM gold.dim_date
    WHERE date_key <> -1
      AND full_date IS NULL
);



-- TEST 5: Unique surrogate keys

SELECT 'dim_customer' AS table_name,
       customer_key AS surrogate_key,
       COUNT(*) AS duplicate_count
FROM gold.dim_customer
GROUP BY customer_key
HAVING COUNT(*) > 1

UNION ALL

SELECT 'dim_product', product_key, COUNT(*)
FROM gold.dim_product
GROUP BY product_key
HAVING COUNT(*) > 1

UNION ALL

SELECT 'dim_seller', seller_key, COUNT(*)
FROM gold.dim_seller
GROUP BY seller_key
HAVING COUNT(*) > 1

UNION ALL

SELECT 'dim_geography', geography_key, COUNT(*)
FROM gold.dim_geography
GROUP BY geography_key
HAVING COUNT(*) > 1

UNION ALL

SELECT 'dim_order_status', order_status_key, COUNT(*)
FROM gold.dim_order_status
GROUP BY order_status_key
HAVING COUNT(*) > 1

UNION ALL

SELECT 'dim_payment', payment_type_key, COUNT(*)
FROM gold.dim_payment_type
GROUP BY payment_type_key
HAVING COUNT(*) > 1

UNION ALL

SELECT 'dim_date', date_key, COUNT(*)
FROM gold.dim_date
GROUP BY date_key
HAVING COUNT(*) > 1;


-- TEST 6: No orphan foreign keys

-- FACT SALES

SELECT 'fact_sales.customer_key' AS failed_relationship,
       f.customer_key AS missing_key
FROM gold.fact_sales f
LEFT JOIN gold.dim_customer d
    ON f.customer_key = d.customer_key
WHERE d.customer_key IS NULL

UNION ALL

SELECT 'fact_sales.product_key', f.product_key
FROM gold.fact_sales f
LEFT JOIN gold.dim_product d
    ON f.product_key = d.product_key
WHERE d.product_key IS NULL

UNION ALL

SELECT 'fact_sales.seller_key', f.seller_key
FROM gold.fact_sales f
LEFT JOIN gold.dim_seller d
    ON f.seller_key = d.seller_key
WHERE d.seller_key IS NULL

UNION ALL

SELECT 'fact_sales.order_status_key', f.order_status_key
FROM gold.fact_sales f
LEFT JOIN gold.dim_order_status d
    ON f.order_status_key = d.order_status_key
WHERE d.order_status_key IS NULL

UNION ALL

SELECT 'fact_sales.purchase_date_key', f.purchase_date_key
FROM gold.fact_sales f
LEFT JOIN gold.dim_date d
    ON f.purchase_date_key = d.date_key
WHERE d.date_key IS NULL

UNION ALL

SELECT 'fact_sales.approved_date_key', f.approved_date_key
FROM gold.fact_sales f
LEFT JOIN gold.dim_date d
    ON f.approved_date_key = d.date_key
WHERE d.date_key IS NULL

UNION ALL

SELECT 'fact_sales.delivered_carrier_date_key', f.delivered_carrier_date_key
FROM gold.fact_sales f
LEFT JOIN gold.dim_date d
    ON f.delivered_carrier_date_key = d.date_key
WHERE d.date_key IS NULL

UNION ALL

SELECT 'fact_sales.delivered_customer_date_key', f.delivered_customer_date_key
FROM gold.fact_sales f
LEFT JOIN gold.dim_date d
    ON f.delivered_customer_date_key = d.date_key
WHERE d.date_key IS NULL

UNION ALL

SELECT 'fact_sales.estimated_delivery_date_key', f.estimated_delivery_date_key
FROM gold.fact_sales f
LEFT JOIN gold.dim_date d
    ON f.estimated_delivery_date_key = d.date_key
WHERE d.date_key IS NULL

-- FACT PAYMENTS

UNION ALL

SELECT 'fact_payments.customer_key', f.customer_key
FROM gold.fact_payments f
LEFT JOIN gold.dim_customer d
    ON f.customer_key = d.customer_key
WHERE d.customer_key IS NULL

UNION ALL

SELECT 'fact_payments.payment_type_key', f.payment_type_key
FROM gold.fact_payments f
LEFT JOIN gold.dim_payment_type d
    ON f.payment_type_key = d.payment_type_key
WHERE d.payment_type_key IS NULL

UNION ALL

SELECT 'fact_payments.purchase_date_key', f.purchase_date_key
FROM gold.fact_payments f
LEFT JOIN gold.dim_date d
    ON f.purchase_date_key = d.date_key
WHERE d.date_key IS NULL

-- FACT REVIEWS

UNION ALL

SELECT 'fact_reviews.customer_key', f.customer_key
FROM gold.fact_reviews f
LEFT JOIN gold.dim_customer d
    ON f.customer_key = d.customer_key
WHERE d.customer_key IS NULL

UNION ALL

SELECT 'fact_reviews.review_date_key', f.review_date_key
FROM gold.fact_reviews f
LEFT JOIN gold.dim_date d
    ON f.review_date_key = d.date_key
WHERE d.date_key IS NULL

UNION ALL

SELECT 'fact_reviews.answer_date_key', f.answer_date_key
FROM gold.fact_reviews f
LEFT JOIN gold.dim_date d
    ON f.answer_date_key = d.date_key
WHERE d.date_key IS NULL

-- CUSTOMER AND SELLER GEOGRAPHY

UNION ALL

SELECT 'dim_customer.geography_key', d.geography_key
FROM gold.dim_customer d
LEFT JOIN gold.dim_geography g
    ON d.geography_key = g.geography_key
WHERE g.geography_key IS NULL

UNION ALL

SELECT 'dim_seller.geography_key', d.geography_key
FROM gold.dim_seller d
LEFT JOIN gold.dim_geography g
    ON d.geography_key = g.geography_key
WHERE g.geography_key IS NULL;



-- TEST 7: Sales total reconciliation

SELECT
    (SELECT SUM(price)
     FROM silver.order_items) AS silver_sales_total,

    (SELECT SUM(price)
     FROM gold.fact_sales) AS gold_sales_total

WHERE
    (SELECT SUM(price)
     FROM silver.order_items)
    <>
    (SELECT SUM(price)
     FROM gold.fact_sales);


     -- TEST 8: Payment total reconciliation

SELECT
    (SELECT SUM(payment_value)
     FROM silver.order_payments) AS silver_payment_total,

    (SELECT SUM(payment_value)
     FROM gold.fact_payments) AS gold_payment_total

WHERE
    (SELECT SUM(payment_value)
     FROM silver.order_payments)
    <>
    (SELECT SUM(payment_value)
     FROM gold.fact_payments);


-- TEST 9: Only one current customer record

SELECT
    customer_unique_id,
    COUNT(*) AS current_record_count
FROM gold.dim_customer
WHERE is_current = 1
GROUP BY customer_unique_id
HAVING COUNT(*) > 1;


-- TEST 10: No negative prices or freight values

SELECT
    order_id,
    order_item_id,
    price,
    freight_value
FROM silver.order_items
WHERE price < 0
   OR freight_value < 0;