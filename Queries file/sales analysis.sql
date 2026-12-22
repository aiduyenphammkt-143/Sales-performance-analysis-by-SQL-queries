SELECT *
FROM sales
LIMIT 10;

--- explore sales table
SELECT COUNT (*) AS total_rows,
		COUNT (DISTINCT s.ProductID) AS products,
		MIN(s.Quantity) AS min_quantity,
		MAX(s.Quantity) AS max_quantity,
		AVG(s.Quantity) AS avg_quantity,
		MIN(s.Discount) AS min_discount,
		MAX(s.Discount) AS max_discount,
		AVG(s.Discount) AS avg_discount,
		MIN(s.TotalPrice) AS min_price,
		MIN(s.TotalPrice) AS max_price,
		AVG(s.TotalPrice) AS avg_price,
		MIN(STRFTIME('%Y-%m-%d',s.SalesDate)) AS min_sales_date,
		MAX(STRFTIME('%Y-%m-%d',s.SalesDate)) AS max_sales_date,
		COUNT(DISTINCT s.TransactionNumber) AS transactions
FROM sales s;

--- explore null values in sales table
SELECT SUM(CASE WHEN SalesID IS NULL THEN 1 ELSE 0 END) AS null_sales_id,
		SUM(CASE WHEN s.SalesPersonID IS NULL THEN 1 ELSE 0 END) AS null_sales_person_id,
		SUM(CASE WHEN s.CustomerID IS NULL THEN 1 ELSE 0 END) AS null_customer_id,
		SUM(CASE WHEN s.ProductID IS NULL THEN 1 ELSE 0 END) AS null_product_id,
		SUM(CASE WHEN s.Quantity IS NULL THEN 1 ELSE 0 END) AS null_quantity,
		SUM(CASE WHEN s.Discount IS NULL THEN 1 ELSE 0 END) AS null_discount,
		SUM(CASE WHEN s.TotalPrice IS NULL THEN 1 ELSE 0 END) AS null_price,
		SUM(CASE WHEN s.SalesDate IS NULL THEN 1 ELSE 0 END) AS null_sales_date,
		SUM(
			CASE WHEN STRFTIME('%Y-%m-%d',s.SalesDate) IS NULL THEN 1
			ELSE 0 END
		) AS invalid_sales_date
FROM sales s;


--- navigate errors in sales date
SELECT *
FROM sales s
WHERE STRFTIME('%Y-%m-%d',s.SalesDate) IS NULL
LIMIT 20;


SELECT CASE WHEN s.SalesDate IS NULL THEN 'Null value'
			WHEN TRIM(s.SalesDate) = '' THEN 'Empty value'
			ELSE 'Invalid format' END
			AS error_date_type,
			COUNT(*) AS error_count,
			ROUND(100.0 * COUNT(*) /
				(SELECT COUNT(*) FROM sales), 
				2) AS pct_error
FROM sales s
WHERE STRFTIME('%Y-%m-%d',s.SalesDate) IS NULL
GROUP BY CASE WHEN s.SalesDate IS NULL THEN 'Null value'
				WHEN TRIM(s.SalesDate) = '' THEN 'Empty value'
				ELSE 'Invalid format' END;


--- count selling days regarding months
SELECT STRFTIME('%Y-%m',s.SalesDate) AS month,
		COUNT(DISTINCT STRFTIME('%Y-%m-%d',s.SalesDate)) AS unique_sales_date_in_month
FROM sales s
WHERE STRFTIME('%Y-%m-%d',s.SalesDate) IS NOT NULL
GROUP BY STRFTIME('%Y-%m',s.SalesDate);


--- explore products table
SELECT *
FROM products
LIMIT 10;


SELECT COUNT(*) AS total_rows,
		COUNT(DISTINCT p.ProductID) AS total_products,
		COUNT(DISTINCT p.CategoryID) AS total_categories,
		MIN(p.Price) AS min_price,
		MAX(p.Price) AS max_price,
		AVG(p.Price) AS avg_price,
		COUNT(DISTINCT p.Class) AS classes
FROM products p;


--- explore null values in products table
SELECT SUM(CASE WHEN ProductName IS NULL THEN 1 ELSE 0 END) AS null_product_name,
		SUM(CASE WHEN p.Price IS NULL THEN 1 ELSE 0 END) AS null_price,
		SUM(CASE WHEN p.CategoryID IS NULL THEN 1 ELSE 0 END) AS null_category,
		SUM(CASE WHEN p.Class IS NULL THEN 1 ELSE 0 END) AS null_class
FROM products p;


--- explore categories table and check null values
SELECT *
FROM categories c 
LIMIT 10;


SELECT COUNT(*) AS total_rows,
		COUNT(DISTINCT c.CategoryID) AS total_categories,
		SUM(CASE WHEN c.CategoryName IS NULL THEN 1 ELSE 0 END) AS null_category_name
FROM categories c;


--- explore customers table and check null values
SELECT *
FROM customers c 
LIMIT 10;

SELECT COUNT(*) AS total_customers,
		SUM(CASE WHEN FirstName IS NULL THEN 1 ELSE 0 END) AS null_first_name,
		SUM(CASE WHEN c.MiddleInitial IS NULL THEN 1 ELSE 0 END) AS null_middle_name,
		SUM(CASE WHEN c.LastName IS NULL THEN 1 ELSE 0 END) AS null_last_name,
		SUM(CASE WHEN c.CityID IS NULL THEN 1 ELSE 0 END) AS null_city_id,
		SUM(CASE WHEN c.Address IS NULL THEN 1 ELSE 0 END) AS null_address
FROM customers c;


--- total revenue and total discount
SELECT ROUND(SUM(s.Quantity * p.Price *(1-s.Discount)),2) AS revenue,
		ROUND(SUM(s.Quantity * p.Price * s.Discount),2) AS total_discount
FROM sales s 
LEFT JOIN products p ON s.ProductID = p.ProductID
WHERE STRFTIME('%Y-%m-%d',s.SalesDate) IS NOT NULL;


--- overall revenue by month
SELECT STRFTIME('%Y-%m', s.SalesDate) AS month,
		ROUND(SUM(s.Quantity * p.Price *(1-s.Discount)),2) AS revenue
FROM sales s LEFT JOIN products p ON s.ProductID = p.ProductID
WHERE STRFTIME('%Y-%m-%d',s.SalesDate) IS NOT NULL
GROUP BY STRFTIME('%Y-%m',s.SalesDate)
ORDER BY month;


--- sales growth MoM
SELECT STRFTIME('%Y-%m', s.SalesDate) AS month,
		ROUND(SUM(s.Quantity * p.Price *(1-s.Discount)),2) AS revenue,
		ROUND(
			(SUM(s.Quantity * p.Price *(1-s.Discount)) /
			LAG(SUM(s.Quantity * p.Price *(1-s.Discount))) 
				OVER (
					ORDER BY STRFTIME('%Y-%m', s.SalesDate)
					)
			- 1) 
			* 100.0
		,2)
		AS growth_MoM
FROM sales s LEFT JOIN products p ON s.ProductID = p.ProductID
WHERE STRFTIME('%Y-%m-%d',s.SalesDate) IS NOT NULL
GROUP BY STRFTIME('%Y-%m',s.SalesDate)
ORDER BY month;


--- Compare MTD Revenue (as of May 09) to previous months
WITH revenue_as_of_9th AS(
	SELECT STRFTIME('%Y-%m', s.SalesDate) AS month,
			ROUND(SUM(s.Quantity * p.Price *(1-s.Discount)),2) AS revenue_as_of_9th
	FROM sales s LEFT JOIN products p ON s.ProductID = p.ProductID
	WHERE (STRFTIME('%Y-%m-%d',s.SalesDate) IS NOT NULL)
			AND 
			(CAST(STRFTIME('%d', s.SalesDate) AS INTEGER) <= 9)
	GROUP BY STRFTIME('%Y-%m',s.SalesDate)
	ORDER BY month
)

SELECT "month",
		revenue_as_of_9th,
		ROUND(
			(revenue_as_of_9th/
				LAG(revenue_as_of_9th) 
				OVER(
					ORDER BY "month"
					)
			- 1) * 100.0
			,2)
		AS MTD_growth_vs_previous_month
FROM revenue_as_of_9th
ORDER BY "month";


--- calculate revenue regarding categories and months and percentage contribution
WITH category_monthly_revenue AS(
	SELECT STRFTIME('%Y-%m', s.SalesDate) AS month,
			c.CategoryName,
			SUM(s.Quantity * p.Price *(1-s.Discount)) AS category_revenue
	FROM sales s 
	LEFT JOIN products p ON s.ProductID = p.ProductID
	LEFT JOIN categories c ON p.CategoryID = c.CategoryID
	WHERE STRFTIME('%Y-%m-%d',s.SalesDate) IS NOT NULL
	GROUP BY STRFTIME('%Y-%m',s.SalesDate), c.CategoryName
	),

monthly_contribution AS(
	SELECT "month",
			CategoryName,
			category_revenue,
			SUM(category_revenue) OVER(PARTITION BY "month") AS monthly_total,
			category_revenue /
			NULLIF(
			SUM(category_revenue) OVER(PARTITION BY "month"),
			0)
			*100.0
			AS pct_monthly_total
	FROM category_monthly_revenue
	),

contribution_change AS(	
	SELECT "month",
			CategoryName,
			category_revenue,
			monthly_total,
			pct_monthly_total,
			pct_monthly_total - LAG(pct_monthly_total) OVER(PARTITION BY CategoryName ORDER BY "month")
			AS pct_contribution_TM_vs_LM
	FROM monthly_contribution
	)
	
SELECT "month",
		CategoryName,
		ROUND(category_revenue,0) AS category_revenue,
		ROUND(monthly_total,0) AS monthly_total,
		ROUND(pct_monthly_total,1) AS pct_monthly_total,
		ROUND(pct_contribution_TM_vs_LM,2) AS pct_contribution_TM_vs_LM
FROM contribution_change
ORDER BY "month", pct_monthly_total DESC;

