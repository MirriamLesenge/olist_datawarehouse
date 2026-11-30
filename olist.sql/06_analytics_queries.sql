USE olist_dwh;
GO

/* =========================================================
   OLIST E-COMMERCE DATA WAREHOUSE
   GOLD LAYER - 8 ANALYTICS QUERIES
   ========================================================= */


/* =========================================================
   Q1. MONTHLY REVENUE AND ORDER COUNT (2017-2018)
   ========================================================= */

SELECT
    d.calendar_year,
    d.month_number,
    d.month_name,
    SUM(fs.price) AS monthly_revenue,
    COUNT(DISTINCT fs.order_id) AS total_orders
FROM gold.fact_sales fs
INNER JOIN gold.dim_date d
    ON fs.purchase_date_key = d.date_key
WHERE d.full_date >= '2017-01-01'
  AND d.full_date < '2019-01-01'
GROUP BY
    d.calendar_year,
    d.month_number,
    d.month_name
ORDER BY
    d.calendar_year,
    d.month_number;


/* =========================================================
   Q2. TOP 10 PRODUCT CATEGORIES BY REVENUE
   ========================================================= */

SELECT TOP 10
    COALESCE(
        NULLIF(p.product_category_name_english, ''),
        'Unknown'
    ) AS product_category,
    SUM(fs.price) AS total_revenue,
    COUNT(DISTINCT fs.order_id) AS total_orders
FROM gold.fact_sales fs
INNER JOIN gold.dim_product p
    ON fs.product_key = p.product_key
GROUP BY
    COALESCE(
        NULLIF(p.product_category_name_english, ''),
        'Unknown'
    )
ORDER BY
    total_revenue DESC;


/* =========================================================
   Q3. TOP 10 SELLERS BY REVENUE AND AVERAGE REVIEW SCORE
   ========================================================= */

WITH seller_order_revenue AS
(
    SELECT
        order_id,
        seller_key,
        SUM(price) AS order_revenue
    FROM gold.fact_sales
    GROUP BY
        order_id,
        seller_key
),
order_review_scores AS
(
    SELECT
        order_id,
        AVG(CAST(review_score AS DECIMAL(10,2))) AS average_review_score
    FROM gold.fact_reviews
    GROUP BY order_id
)
SELECT TOP 10
    s.seller_id,
    s.seller_city,
    s.seller_state,
    SUM(sor.order_revenue) AS total_revenue,
    COUNT(DISTINCT sor.order_id) AS total_orders,
    AVG(ors.average_review_score) AS average_review_score
FROM seller_order_revenue sor
INNER JOIN gold.dim_seller s
    ON sor.seller_key = s.seller_key
LEFT JOIN order_review_scores ors
    ON sor.order_id = ors.order_id
GROUP BY
    s.seller_id,
    s.seller_city,
    s.seller_state
ORDER BY
    total_revenue DESC;


/* =========================================================
   Q4. PERCENTAGE OF DELIVERED ORDERS THAT WERE LATE BY STATE
   ========================================================= */

WITH order_delivery AS
(
    SELECT
        order_id,
        customer_key,
        MAX(is_late) AS is_late
    FROM gold.fact_sales
    GROUP BY
        order_id,
        customer_key
)
SELECT
    c.customer_state,
    COUNT(*) AS delivered_orders,
    SUM(CASE WHEN od.is_late = 1 THEN 1 ELSE 0 END) AS late_orders,
    CAST(
        100.0 * SUM(CASE WHEN od.is_late = 1 THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS late_delivery_percentage
FROM order_delivery od
INNER JOIN gold.dim_customer c
    ON od.customer_key = c.customer_key
WHERE od.is_late IS NOT NULL
GROUP BY c.customer_state
ORDER BY late_delivery_percentage DESC;


/* =========================================================
   Q5. AVERAGE DELIVERY DAYS BY SELLER-TO-CUSTOMER STATE ROUTE
   TOP 10 ROUTES
   ========================================================= */

WITH order_routes AS
(
    SELECT
        order_id,
        seller_key,
        customer_key,
        MAX(days_to_deliver) AS days_to_deliver
    FROM gold.fact_sales
    GROUP BY
        order_id,
        seller_key,
        customer_key
)
SELECT TOP 10
    s.seller_state,
    c.customer_state,
    COUNT(DISTINCT r.order_id) AS total_orders,
    AVG(CAST(r.days_to_deliver AS DECIMAL(10,2)))
        AS average_delivery_days
FROM order_routes r
INNER JOIN gold.dim_seller s
    ON r.seller_key = s.seller_key
INNER JOIN gold.dim_customer c
    ON r.customer_key = c.customer_key
WHERE r.days_to_deliver IS NOT NULL
GROUP BY
    s.seller_state,
    c.customer_state
ORDER BY
    total_orders DESC;


/* =========================================================
   Q6. PAYMENT TYPE MIX BY REVENUE AND AVERAGE INSTALLMENTS
   ========================================================= */

WITH payment_summary AS
(
    SELECT
        pt.payment_type,
        SUM(fp.payment_value) AS total_payment_revenue,
        COUNT(DISTINCT fp.order_id) AS total_orders,
        AVG(CAST(fp.payment_installments AS DECIMAL(10,2)))
            AS average_installments
    FROM gold.fact_payments fp
    INNER JOIN gold.dim_payment_type pt
        ON fp.payment_type_key = pt.payment_type_key
    GROUP BY pt.payment_type
)
SELECT
    payment_type,
    total_payment_revenue,
    total_orders,
    average_installments,
    CAST(
        100.0 * total_payment_revenue
        / NULLIF(SUM(total_payment_revenue) OVER (), 0)
        AS DECIMAL(10,2)
    ) AS revenue_percentage
FROM payment_summary
ORDER BY total_payment_revenue DESC;


/* =========================================================
   Q7. REPEAT CUSTOMER RATE
   Customers with more than one distinct order
   ========================================================= */

WITH customer_order_counts AS
(
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT fs.order_id) AS total_orders
    FROM gold.fact_sales fs
    INNER JOIN gold.dim_customer c
        ON fs.customer_key = c.customer_key
    WHERE c.customer_unique_id IS NOT NULL
      AND c.customer_unique_id <> ''
      AND fs.customer_key <> -1
    GROUP BY c.customer_unique_id
)
SELECT
    COUNT(*) AS total_customers,
    SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END)
        AS repeat_customers,
    CAST(
        100.0 * SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS repeat_customer_rate_percentage
FROM customer_order_counts;


/* =========================================================
   Q8. DOES LATE DELIVERY AFFECT CUSTOMER REVIEW SCORES?
   ========================================================= */

WITH order_delivery AS
(
    SELECT
        order_id,
        MAX(is_late) AS is_late
    FROM gold.fact_sales
    GROUP BY order_id
)
SELECT
    CASE
        WHEN od.is_late = 1 THEN 'Late Delivery'
        WHEN od.is_late = 0 THEN 'On-Time Delivery'
    END AS delivery_status,
    COUNT(fr.review_id) AS total_reviews,
    AVG(CAST(fr.review_score AS DECIMAL(10,2)))
        AS average_review_score
FROM order_delivery od
INNER JOIN gold.fact_reviews fr
    ON od.order_id = fr.order_id
WHERE od.is_late IS NOT NULL
GROUP BY od.is_late
ORDER BY od.is_late;
GO
