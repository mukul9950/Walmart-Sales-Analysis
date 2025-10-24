-- Task 1: Identifying the Top Branch by Sales Growth Rate--

select * from sales;
WITH monthly_sales AS (
    SELECT
        Branch,
        DATE_FORMAT(STR_TO_DATE(`Date`, '%d-%m-%Y'), '%Y-%m') AS ym,
        SUM(Total) AS total_sales
    FROM sales
    GROUP BY Branch, ym
),
sales_growth AS (
    SELECT
        Branch,
        ym,
        total_sales,
        LAG(total_sales) OVER (PARTITION BY Branch ORDER BY ym) AS prev_sales
    FROM monthly_sales
)
SELECT Branch, ym,
       ROUND(((total_sales - prev_sales) / prev_sales) * 100, 2) AS growth_rate
FROM sales_growth
WHERE prev_sales IS NOT NULL
ORDER BY growth_rate DESC
LIMIT 1;

-- Task 2: Finding the Most Profitable Product Line for Each Branch--

WITH ranked_products AS (
 SELECT
 branch,
 product_line,
 SUM(total) AS total_profit,
 RANK() OVER (PARTITION BY branch ORDER BY SUM(total) DESC)
AS rnk
 FROM sales
 GROUP BY branch, product_line
)
SELECT branch, product_line, total_profit
FROM ranked_products
WHERE rnk = 1;


-- task 3 -ANALYZING CUSTOMER SEGMENTATION BASED ON SPENDING --

SELECT
 customer_id,
 AVG(total) AS avg_spending,
 CASE
 WHEN AVG(total) > 325 THEN 'High Spender'
 WHEN AVG(total) BETWEEN 200 AND 325 THEN 'Medium Spender'
 ELSE 'Low Spender'
 END AS spending_category
FROM sales
GROUP BY customer_id;

-- task 4 -Detecting Anomalies in Sales Transactions--

SELECT invoice_id, product_line, total
FROM sales
WHERE total > (SELECT AVG(total) + 2 * STDDEV(total)
FROM sales)
 OR total < (SELECT AVG(total) - 2 * STDDEV(total)
FROM sales);

-- Task 5: Most Popular Payment Method by City --

WITH payment_rank AS (
 SELECT city, payment, COUNT(*) AS
payment_count,
 RANK() OVER (PARTITION BY city ORDER BY
COUNT(*) DESC) AS rnk
 FROM sales
 GROUP BY city, payment
)
SELECT city, payment, payment_count
FROM payment_rank
WHERE rnk = 1;

-- Task 6: Monthly Sales Distribution by Gender--

SELECT
    DATE_FORMAT(STR_TO_DATE(`Date`, '%d-%m-%Y'), '%Y-%m') AS month,
    Gender,
    SUM(Total) AS total_sales
FROM sales
GROUP BY month, Gender
ORDER BY month, Gender;

-- Task 7: Best Product Line by Customer Type --

SELECT
 customer_type,
 product_line,
 SUM(total) AS total_sales
FROM sales
GROUP BY customer_type, product_line
ORDER BY total_sales DESC;

-- Task 8: Identifying Repeat Customers --

SELECT DISTINCT s1.Customer_ID
FROM sales s1
JOIN sales s2 
  ON s1.Customer_ID = s2.Customer_ID
 AND s1.Invoice_ID <> s2.Invoice_ID
 AND ABS(DATEDIFF(STR_TO_DATE(s1.Date, '%d-%m-%Y'),
                  STR_TO_DATE(s2.Date, '%d-%m-%Y'))) <= 30;


-- Task 9: Finding Top 5 Customers by Sales Volume --

SELECT customer_id, SUM(total) AS total_sales
FROM sales
GROUP BY customer_id
ORDER BY total_sales DESC
LIMIT 5;

-- Task 10: Analyzing Sales Trends by Day of the Week --

SELECT
    DAYNAME(STR_TO_DATE(`Date`, '%d-%m-%Y')) AS day_of_week,
    SUM(Total) AS total_sales
FROM sales
GROUP BY day_of_week
ORDER BY total_sales DESC;