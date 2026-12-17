WITH customer_last_purchase AS(
SELECT 
	cohort_year,
	customerkey,
	cleaned_name,
	orderdate, 
	first_purchase_date,
	ROW_NUMBER () OVER ( PARTITION BY customerkey ORDER BY orderdate DESC) AS rn
 FROM
	cohort_analysis
), churned_customers AS (
		SELECT 
		cohort_year,
		customerkey,
		cleaned_name,
		orderdate AS last_purchase_date,
		CASE 
			WHEN orderdate < (SELECT max (orderdate) FROM sales) - INTERVAL '6 months' THEN 'Churned'
			ELSE 'Active'
		END AS customer_status
		FROM customer_last_purchase 
		WHERE rn=1
			AND first_purchase_date < (SELECT max (orderdate) FROM sales) - INTERVAL '6 months'
)
SELECT
	cohort_year,
	customer_status,
	count (customerkey),
	SUM(count (customerkey)) OVER(PARTITION BY cohort_year) AS total_customer,
	ROUND( count (customerkey) / SUM(count (customerkey)) OVER(PARTITION BY cohort_year), 2) AS status_percentage
FROM
	churned_customers
GROUP BY 
	cohort_year,
	customer_status
	
;


