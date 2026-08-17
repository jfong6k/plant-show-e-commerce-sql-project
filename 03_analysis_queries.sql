-- ============================================================
-- PLANT SHOP E-COMMERCE SQL PROJECT — ANALYTICAL QUERIES
-- Written and tested for PostgreSQL.
-- ============================================================

-- ------------------------------------------------------------
-- 1. NET REVENUE PER ORDER, ROLLED UP BY MONTH
-- ------------------------------------------------------------
WITH order_revenue AS (
    SELECT
        o.order_id,
        o.order_date,
        SUM(oi.quantity * oi.unit_price) AS gross_amount,
        o.discount_amount,
        SUM(oi.quantity * oi.unit_price) - o.discount_amount AS net_amount
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'completed'
    GROUP BY o.order_id, o.order_date, o.discount_amount
)
SELECT
    DATE_TRUNC('month', order_date)::DATE AS month,
    COUNT(*)                       AS num_orders,
    ROUND(SUM(gross_amount), 2)    AS gross_revenue,
    ROUND(SUM(discount_amount), 2) AS total_discounts,
    ROUND(SUM(net_amount), 2)      AS net_revenue,
    ROUND(AVG(net_amount), 2)      AS avg_order_value
FROM order_revenue
GROUP BY 1
ORDER BY 1;

-- ------------------------------------------------------------
-- 2. REVENUE BY SEASON (spring/summer are peak growing season)
-- ------------------------------------------------------------
WITH order_revenue AS (
    SELECT
        o.order_id, o.season,
        SUM(oi.quantity * oi.unit_price) - o.discount_amount AS net_amount
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'completed'
    GROUP BY o.order_id, o.season, o.discount_amount
)
SELECT
    season,
    COUNT(*)                    AS num_orders,
    ROUND(SUM(net_amount), 2)   AS net_revenue,
    ROUND(AVG(net_amount), 2)   AS avg_order_value
FROM order_revenue
GROUP BY season
ORDER BY net_revenue DESC;

-- ------------------------------------------------------------
-- 3. TOP 10 PRODUCTS BY REVENUE
-- ------------------------------------------------------------
SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    SUM(oi.quantity)                                           AS units_sold,
    ROUND(SUM(oi.quantity * oi.unit_price), 2)                 AS total_revenue,
    ROUND(SUM(oi.quantity * (oi.unit_price - p.unit_cost)), 2) AS total_profit
FROM order_items oi
JOIN orders o     ON o.order_id = oi.order_id
JOIN products p   ON p.product_id = oi.product_id
JOIN categories c ON c.category_id = p.category_id
WHERE o.order_status = 'completed'
GROUP BY p.product_id, p.product_name, c.category_name
ORDER BY total_revenue DESC
LIMIT 10;

-- ------------------------------------------------------------
-- 4. REVENUE AND MARGIN BY CATEGORY
-- ------------------------------------------------------------
SELECT
    c.category_name,
    COUNT(DISTINCT o.order_id)                                    AS orders_containing_category,
    SUM(oi.quantity)                                              AS units_sold,
    ROUND(SUM(oi.quantity * oi.unit_price), 2)                    AS revenue,
    ROUND(SUM(oi.quantity * (oi.unit_price - p.unit_cost)), 2)    AS profit,
    ROUND(100.0 * SUM(oi.quantity * (oi.unit_price - p.unit_cost))
          / NULLIF(SUM(oi.quantity * oi.unit_price), 0), 1)       AS margin_pct
FROM order_items oi
JOIN orders o     ON o.order_id = oi.order_id
JOIN products p   ON p.product_id = oi.product_id
JOIN categories c ON c.category_id = p.category_id
WHERE o.order_status = 'completed'
GROUP BY c.category_name
ORDER BY revenue DESC;

-- ------------------------------------------------------------
-- 5. PLANT SURVIVAL RATE BY PRODUCT
-- Domain-specific metric: what % of reviewed plants survived shipping/care?
-- Useful for flagging fragile SKUs (e.g. Fiddle Leaf Fig, Calathea) that
-- may need better packaging or clearer care instructions.
-- ------------------------------------------------------------
SELECT
    p.product_name,
    p.difficulty_level,
    COUNT(r.review_id)                                              AS num_reviews,
    COUNT(*) FILTER (WHERE r.plant_survived = TRUE)                 AS survived_count,
    ROUND(100.0 * COUNT(*) FILTER (WHERE r.plant_survived = TRUE)
          / NULLIF(COUNT(*) FILTER (WHERE r.plant_survived IS NOT NULL), 0), 1) AS survival_rate_pct,
    ROUND(AVG(r.rating), 2)                                         AS avg_rating
FROM products p
JOIN reviews r ON r.product_id = p.product_id
WHERE r.plant_survived IS NOT NULL   -- excludes hard-goods reviews (pots, tools, soil)
GROUP BY p.product_name, p.difficulty_level
HAVING COUNT(r.review_id) >= 3
ORDER BY survival_rate_pct ASC;

-- ------------------------------------------------------------
-- 6. PET-SAFE PLANT SALES vs. NON-PET-SAFE
-- ------------------------------------------------------------
SELECT
    CASE WHEN p.pet_safe THEN 'Pet-safe' ELSE 'Not pet-safe' END AS pet_safety,
    COUNT(DISTINCT p.product_id)                AS num_products,
    SUM(oi.quantity)                            AS units_sold,
    ROUND(SUM(oi.quantity * oi.unit_price), 2)  AS revenue
FROM order_items oi
JOIN orders o   ON o.order_id = oi.order_id
JOIN products p ON p.product_id = oi.product_id
WHERE o.order_status = 'completed'
  AND p.pet_safe IS NOT NULL   -- plants only, hard goods excluded
GROUP BY pet_safety
ORDER BY revenue DESC;

-- ------------------------------------------------------------
-- 7. SALES BY LIGHT REQUIREMENT & DIFFICULTY LEVEL
-- Helps merchandising decide what to feature for beginner customers
-- ------------------------------------------------------------
SELECT
    p.light_requirement,
    p.difficulty_level,
    SUM(oi.quantity)                            AS units_sold,
    ROUND(SUM(oi.quantity * oi.unit_price), 2)  AS revenue
FROM order_items oi
JOIN orders o   ON o.order_id = oi.order_id
JOIN products p ON p.product_id = oi.product_id
WHERE o.order_status = 'completed'
  AND p.light_requirement IS NOT NULL
GROUP BY p.light_requirement, p.difficulty_level
ORDER BY revenue DESC;

-- ------------------------------------------------------------
-- 8. CUSTOMER LIFETIME VALUE (CLV) — TOP 15 CUSTOMERS
-- ------------------------------------------------------------
WITH order_totals AS (
    SELECT
        o.order_id,
        o.customer_id,
        SUM(oi.quantity * oi.unit_price) - o.discount_amount AS net_amount
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'completed'
    GROUP BY o.order_id, o.customer_id, o.discount_amount
)
SELECT
    cu.customer_id,
    cu.first_name || ' ' || cu.last_name AS customer_name,
    cu.customer_segment,
    COUNT(ot.order_id)             AS num_orders,
    ROUND(SUM(ot.net_amount), 2)   AS lifetime_value
FROM customers cu
JOIN order_totals ot ON ot.customer_id = cu.customer_id
GROUP BY cu.customer_id, customer_name, cu.customer_segment
ORDER BY lifetime_value DESC
LIMIT 15;

-- ------------------------------------------------------------
-- 9. RFM SEGMENTATION (Recency, Frequency, Monetary)
-- ------------------------------------------------------------
WITH order_totals AS (
    SELECT
        o.order_id,
        o.customer_id,
        o.order_date,
        SUM(oi.quantity * oi.unit_price) - o.discount_amount AS net_amount
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'completed'
    GROUP BY o.order_id, o.customer_id, o.order_date, o.discount_amount
),
customer_summary AS (
    SELECT
        customer_id,
        MAX(order_date) AS last_order_date,
        COUNT(*)         AS frequency,
        SUM(net_amount)  AS monetary
    FROM order_totals
    GROUP BY customer_id
),
rfm_base AS (
    SELECT
        customer_id,
        (SELECT MAX(order_date) FROM orders) - last_order_date AS recency_days,
        frequency,
        ROUND(monetary, 2) AS monetary
    FROM customer_summary
),
rfm_scored AS (
    SELECT
        customer_id,
        recency_days,
        frequency,
        monetary,
        NTILE(4) OVER (ORDER BY recency_days ASC) AS r_score,
        NTILE(4) OVER (ORDER BY frequency DESC)   AS f_score,
        NTILE(4) OVER (ORDER BY monetary DESC)    AS m_score
    FROM rfm_base
)
SELECT
    customer_id,
    recency_days,
    frequency,
    monetary,
    r_score, f_score, m_score,
    CASE
        WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
        WHEN r_score >= 3 AND f_score >= 3                  THEN 'Loyal Customers'
        WHEN r_score >= 4 AND f_score <= 2                  THEN 'New/Promising'
        WHEN r_score <= 2 AND f_score >= 3                  THEN 'At Risk'
        WHEN r_score <= 2 AND f_score <= 2                  THEN 'Hibernating'
        ELSE 'Needs Attention'
    END AS customer_segment
FROM rfm_scored
ORDER BY monetary DESC;

-- ------------------------------------------------------------
-- 10. MONTHLY COHORT RETENTION
-- ------------------------------------------------------------
WITH cohort AS (
    SELECT customer_id, DATE_TRUNC('month', signup_date)::DATE AS cohort_month
    FROM customers
),
activity AS (
    SELECT DISTINCT customer_id, DATE_TRUNC('month', order_date)::DATE AS order_month
    FROM orders
    WHERE order_status = 'completed'
),
cohort_activity AS (
    SELECT
        c.cohort_month,
        a.order_month,
        (DATE_PART('year', a.order_month) - DATE_PART('year', c.cohort_month)) * 12
          + (DATE_PART('month', a.order_month) - DATE_PART('month', c.cohort_month)) AS month_number,
        a.customer_id
    FROM cohort c
    JOIN activity a ON a.customer_id = c.customer_id
    WHERE a.order_month >= c.cohort_month
),
cohort_size AS (
    SELECT cohort_month, COUNT(*) AS num_customers
    FROM cohort
    GROUP BY cohort_month
)
SELECT
    ca.cohort_month,
    cs.num_customers AS cohort_size,
    ca.month_number,
    COUNT(DISTINCT ca.customer_id) AS active_customers,
    ROUND(100.0 * COUNT(DISTINCT ca.customer_id) / cs.num_customers, 1) AS retention_pct
FROM cohort_activity ca
JOIN cohort_size cs ON cs.cohort_month = ca.cohort_month
GROUP BY ca.cohort_month, cs.num_customers, ca.month_number
ORDER BY ca.cohort_month, ca.month_number;

-- ------------------------------------------------------------
-- 11. PRODUCT AFFINITY / "FREQUENTLY BOUGHT TOGETHER"
-- e.g. plant + matching planter + soil
-- ------------------------------------------------------------
SELECT
    p1.product_name AS product_a,
    p2.product_name AS product_b,
    COUNT(*)         AS times_bought_together
FROM order_items oi1
JOIN order_items oi2
    ON oi1.order_id = oi2.order_id
   AND oi1.product_id < oi2.product_id
JOIN products p1 ON p1.product_id = oi1.product_id
JOIN products p2 ON p2.product_id = oi2.product_id
GROUP BY p1.product_name, p2.product_name
HAVING COUNT(*) >= 3
ORDER BY times_bought_together DESC
LIMIT 15;

-- ------------------------------------------------------------
-- 12. ORDER STATUS BREAKDOWN & RETURN RATE
-- Plant shops often see higher returns due to shipping damage
-- ------------------------------------------------------------
SELECT
    order_status,
    COUNT(*)                                           AS num_orders,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_all_orders
FROM orders
GROUP BY order_status
ORDER BY num_orders DESC;

-- ------------------------------------------------------------
-- 13. RUNNING TOTAL OF DAILY NET REVENUE (WINDOW FUNCTION)
-- ------------------------------------------------------------
WITH order_totals AS (
    SELECT
        o.order_id,
        o.order_date::DATE AS order_day,
        SUM(oi.quantity * oi.unit_price) - o.discount_amount AS net_amount
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'completed'
    GROUP BY o.order_id, o.order_date, o.discount_amount
),
daily_revenue AS (
    SELECT order_day, SUM(net_amount) AS daily_net_revenue
    FROM order_totals
    GROUP BY order_day
)
SELECT
    order_day,
    ROUND(daily_net_revenue, 2) AS daily_net_revenue,
    ROUND(SUM(daily_net_revenue) OVER (ORDER BY order_day), 2) AS running_total
FROM daily_revenue
ORDER BY order_day;

-- ------------------------------------------------------------
-- 14. CUSTOMER SEGMENT COMPARISON (standard / vip / wholesale)
-- Wholesale = florists, offices, interior plantscapers buying in bulk
-- ------------------------------------------------------------
WITH order_totals AS (
    SELECT
        o.order_id,
        o.customer_id,
        SUM(oi.quantity * oi.unit_price) - o.discount_amount AS net_amount
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'completed'
    GROUP BY o.order_id, o.customer_id, o.discount_amount
)
SELECT
    cu.customer_segment,
    COUNT(DISTINCT cu.customer_id) AS num_customers,
    COUNT(ot.order_id)             AS num_orders,
    ROUND(AVG(ot.net_amount), 2)   AS avg_order_value,
    ROUND(SUM(ot.net_amount), 2)   AS total_revenue
FROM customers cu
JOIN order_totals ot ON ot.customer_id = cu.customer_id
GROUP BY cu.customer_segment
ORDER BY total_revenue DESC;

-- ------------------------------------------------------------
-- 15. WIN-BACK LIST — customers inactive 90+ days
-- ------------------------------------------------------------
WITH last_order AS (
    SELECT customer_id, MAX(order_date) AS last_order_date
    FROM orders
    WHERE order_status = 'completed'
    GROUP BY customer_id
)
SELECT
    cu.customer_id,
    cu.first_name || ' ' || cu.last_name AS customer_name,
    cu.email,
    lo.last_order_date,
    (SELECT MAX(order_date) FROM orders) - lo.last_order_date AS days_since_last_order
FROM customers cu
JOIN last_order lo ON lo.customer_id = cu.customer_id
WHERE (SELECT MAX(order_date) FROM orders) - lo.last_order_date > INTERVAL '90 days'
ORDER BY days_since_last_order DESC;
