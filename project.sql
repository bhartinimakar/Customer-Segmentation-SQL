CREATE DATABASE IF NOT EXISTS project;

USE rfm_project;

CREATE TABLE invoices (
    invoice_no VARCHAR(20),
    customer_id INT,
    invoice_date DATE,
    total_amount DECIMAL(12,2)
);
SELECT
    customer_id,
    COUNT(DISTINCT invoice_no) AS frequency,
    SUM(total_amount) AS monetary
FROM invoices
GROUP BY customer_id;
SHOW TABLES FROM rfm_project;
SELECT COUNT(*) FROM `invoice_level_rfm.csv`;
INSERT INTO invoices (invoice_no, customer_id, invoice_date, total_amount)
SELECT invoice_no, customer_id, invoice_date, total_amount
FROM `invoice_level_rfm.csv`;
SELECT COUNT(*) FROM invoices;
SELECT
    customer_id,
    COUNT(DISTINCT invoice_no) AS frequency,
    SUM(total_amount) AS monetary
FROM invoices
GROUP BY customer_id;
SELECT
    customer_id,
    MAX(invoice_date) AS last_purchase,
    DATEDIFF((SELECT MAX(invoice_date) FROM invoices),
             MAX(invoice_date)) AS recency
FROM invoices
GROUP BY customer_id;
WITH rfm_base AS (
    SELECT
        customer_id,
        DATEDIFF((SELECT MAX(invoice_date) FROM invoices),
                 MAX(invoice_date)) AS recency,
        COUNT(DISTINCT invoice_no) AS frequency,
        SUM(total_amount) AS monetary
    FROM invoices
    GROUP BY customer_id
)
SELECT * FROM rfm_base;
WITH rfm_base AS (
    SELECT
        customer_id,
        DATEDIFF((SELECT MAX(invoice_date) FROM invoices),
                 MAX(invoice_date)) AS recency,
        COUNT(DISTINCT invoice_no) AS frequency,
        SUM(total_amount) AS monetary
    FROM invoices
    GROUP BY customer_id
),
rfm_scores AS (
    SELECT *,
        NTILE(5) OVER (ORDER BY recency DESC)  AS r_score,
        NTILE(5) OVER (ORDER BY frequency ASC) AS f_score,
        NTILE(5) OVER (ORDER BY monetary ASC)  AS m_score
    FROM rfm_base
)
SELECT * FROM rfm_scores;
WITH rfm_base AS (
    SELECT
        customer_id,
        DATEDIFF((SELECT MAX(invoice_date) FROM invoices),
                 MAX(invoice_date)) AS recency,
        COUNT(DISTINCT invoice_no) AS frequency,
        SUM(total_amount) AS monetary
    FROM invoices
    GROUP BY customer_id
),
rfm_scores AS (
    SELECT *,
        NTILE(5) OVER (ORDER BY recency DESC)  AS r_score,
        NTILE(5) OVER (ORDER BY frequency ASC) AS f_score,
        NTILE(5) OVER (ORDER BY monetary ASC)  AS m_score
    FROM rfm_base
)
SELECT r_score, COUNT(*) AS customers
FROM rfm_scores
GROUP BY r_score
ORDER BY r_score;
 WITH rfm_base AS (
    SELECT
        customer_id,
        DATEDIFF((SELECT MAX(invoice_date) FROM invoices),
                 MAX(invoice_date)) AS recency,
        COUNT(DISTINCT invoice_no) AS frequency,
        SUM(total_amount) AS monetary
    FROM invoices
    GROUP BY customer_id
),
rfm_scores AS (
    SELECT *,
        NTILE(5) OVER (ORDER BY recency DESC)  AS r_score,
        NTILE(5) OVER (ORDER BY frequency ASC) AS f_score,
        NTILE(5) OVER (ORDER BY monetary ASC)  AS m_score
    FROM rfm_base
),
rfm_final AS (
    SELECT *,
        CASE
            WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
            WHEN r_score >= 3 AND f_score >= 3 THEN 'Loyal'
            WHEN r_score <= 2 AND f_score >= 3 THEN 'At Risk'
            WHEN r_score <= 2 AND f_score <= 2 THEN 'Lost'
            ELSE 'Potential'
        END AS segment
    FROM rfm_scores
)
SELECT segment, COUNT(*) AS customers
FROM rfm_final
GROUP BY segment
ORDER BY customers DESC;
WITH rfm_base AS (
    SELECT
        customer_id,
        DATEDIFF((SELECT MAX(invoice_date) FROM invoices),
                 MAX(invoice_date)) AS recency,
        COUNT(DISTINCT invoice_no) AS frequency,
        SUM(total_amount) AS monetary
    FROM invoices
    GROUP BY customer_id
),
rfm_scores AS (
    SELECT *,
        NTILE(5) OVER (ORDER BY recency DESC)  AS r_score,
        NTILE(5) OVER (ORDER BY frequency ASC) AS f_score,
        NTILE(5) OVER (ORDER BY monetary ASC)  AS m_score
    FROM rfm_base
),
rfm_final AS (
    SELECT *,
        CASE
            WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
            WHEN r_score >= 3 AND f_score >= 3 THEN 'Loyal'
            WHEN r_score <= 2 AND f_score >= 3 THEN 'At Risk'
            WHEN r_score <= 2 AND f_score <= 2 THEN 'Lost'
            ELSE 'Potential'
        END AS segment
    FROM rfm_scores
)
SELECT
    segment,
    COUNT(*) AS customers,
    ROUND(SUM(monetary), 0) AS revenue,
    ROUND(SUM(monetary) * 100.0 / SUM(SUM(monetary)) OVER (), 1) AS pct_revenue
FROM rfm_final
GROUP BY segment
ORDER BY revenue DESC;WITH rfm_base AS (
    SELECT
        customer_id,
        DATEDIFF((SELECT MAX(invoice_date) FROM invoices),
                 MAX(invoice_date)) AS recency,
        COUNT(DISTINCT invoice_no) AS frequency,
        SUM(total_amount) AS monetary
    FROM invoices
    GROUP BY customer_id
),
rfm_scores AS (
    SELECT *,
        NTILE(5) OVER (ORDER BY recency DESC)  AS r_score,
        NTILE(5) OVER (ORDER BY frequency ASC) AS f_score,
        NTILE(5) OVER (ORDER BY monetary ASC)  AS m_score
    FROM rfm_base
),
rfm_final AS (
    SELECT *,
        CASE
            WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
            WHEN r_score >= 3 AND f_score >= 3 THEN 'Loyal'
            WHEN r_score <= 2 AND f_score >= 3 THEN 'At Risk'
            WHEN r_score <= 2 AND f_score <= 2 THEN 'Lost'
            ELSE 'Potential'
        END AS segment
    FROM rfm_scores
)
SELECT
    segment,
    COUNT(*) AS customers,
    ROUND(SUM(monetary), 0) AS revenue,
    ROUND(SUM(monetary) * 100.0 / SUM(SUM(monetary)) OVER (), 1) AS pct_revenue
FROM rfm_final
GROUP BY segment
ORDER BY revenue DESC;
WITH rfm_base AS (
    SELECT
        customer_id,
        DATEDIFF((SELECT MAX(invoice_date) FROM invoices),
                 MAX(invoice_date)) AS recency,
        COUNT(DISTINCT invoice_no) AS frequency,
        SUM(total_amount) AS monetary
    FROM invoices
    GROUP BY customer_id
),
rfm_scores AS (
    SELECT *,
        NTILE(5) OVER (ORDER BY recency DESC)  AS r_score,
        NTILE(5) OVER (ORDER BY frequency ASC) AS f_score,
        NTILE(5) OVER (ORDER BY monetary ASC)  AS m_score
    FROM rfm_base
),
rfm_final AS (
    SELECT *,
        CASE
            WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
            WHEN r_score >= 3 AND f_score >= 3 THEN 'Loyal'
            WHEN r_score <= 2 AND f_score >= 3 THEN 'At Risk'
            WHEN r_score <= 2 AND f_score <= 2 THEN 'Lost'
            ELSE 'Potential'
        END AS segment
    FROM rfm_scores
)
SELECT
    segment,
    COUNT(*) AS customers,
    ROUND(SUM(monetary), 0) AS revenue,
    ROUND(SUM(monetary) * 100.0 / SUM(SUM(monetary)) OVER (), 1) AS pct_revenue
FROM rfm_final
GROUP BY segment
ORDER BY revenue DESC;
WITH rfm_base AS (
    SELECT
        customer_id,
        DATEDIFF((SELECT MAX(invoice_date) FROM invoices),
                 MAX(invoice_date)) AS recency,
        COUNT(DISTINCT invoice_no) AS frequency,
        SUM(total_amount) AS monetary
    FROM invoices
    GROUP BY customer_id
),
rfm_scores AS (
    SELECT *,
        NTILE(5) OVER (ORDER BY recency DESC)  AS r_score,
        NTILE(5) OVER (ORDER BY frequency ASC) AS f_score,
        NTILE(5) OVER (ORDER BY monetary ASC)  AS m_score
    FROM rfm_base
),
rfm_final AS (
    SELECT *,
        CASE
            WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
            WHEN r_score >= 3 AND f_score >= 3 THEN 'Loyal'
            WHEN r_score <= 2 AND f_score >= 3 THEN 'At Risk'
            WHEN r_score <= 2 AND f_score <= 2 THEN 'Lost'
            ELSE 'Potential'
        END AS segment
    FROM rfm_scores
)
SELECT customer_id, recency, frequency, ROUND(monetary, 2) AS monetary
FROM rfm_final
WHERE segment = 'At Risk' AND m_score >= 4
ORDER BY monetary DESC
LIMIT 20;