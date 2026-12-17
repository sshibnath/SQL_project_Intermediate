SELECT 
ca.cohort_year,
sum(ca.total_net_revenue) AS yearly_revenue
FROM cohort_analysis ca
GROUP BY ca.cohort_year;