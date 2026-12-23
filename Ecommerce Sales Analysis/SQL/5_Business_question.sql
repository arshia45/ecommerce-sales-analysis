-- Business Question
/*Q1.Which location is generating the highest revenue?*/
select location,
      round(sum(net_amount),0)as Total_revenue
from combined_analysis
group by location
order by Total_revenue desc
limit 3;

/*Q2.Which year generate the total revenue?*/
select year(transaction_date) as transaction_year,
	  round(sum(net_amount),0)as Total_revenue
from combined_analysis
where transaction_date is not null
group by transaction_year
order by Total_revenue desc;

/*Q3.Which category contribute the most to overall sales?*/
with category_sales as(
select category,
      round(sum(net_amount),0)as Total_sales
from combined_analysis
where category is not null
group by category )

select category,
	   total_sales,
       sum(total_sales) over()as overall_sales,
       concat(round((cast(total_sales as float)/sum(total_sales) over())*100,2),'%')as percentage_of_total
from category_sales;


/*Q4.Which acquistion channel brings the highest no of customer?*/
select acquisition_channel,
      count(distinct customer_id) as no_of_customer
from combined_analysis
where acquisition_channel is not null
group by acquisition_channel;

/*Q5.which age group generate the highest revenue?*/
 Select
    Case
        WHEN age BETWEEN 18 AND 25 THEN '18-25'
        WHEN age BETWEEN 26 AND 35 THEN '26-35'
        WHEN age BETWEEN 36 AND 45 THEN '36-45'
        WHEN age BETWEEN 46 AND 55 THEN '46-55'
        WHEN age BETWEEN 56 AND 65 THEN '56-65'
    END AS age_group,

    ROUND(SUM(net_amount), 0) AS total_revenue

from combined_analysis
where age between 18 and 65
group by age_group
order by total_revenue DESC;

/*Q6.Which product category received the highest total discount amount?*/
select category,
       round(sum(gross_amount - net_amount),0)as Total_discount
from combined_analysis
where net_amount is not null
group by category
order by Total_discount desc;

/*Q7.Which customers are the frequent buyers?*/
select customer_id,
       count(distinct transaction_id) as Total_transaction
from combined_analysis
group by customer_id
having Total_transaction >1
order by Total_transaction desc
limit 5;

/*Q8.Which age group has the highest purchase frequency?*/
 Select
    Case
        WHEN age BETWEEN 18 AND 25 THEN '18-25'
        WHEN age BETWEEN 26 AND 35 THEN '26-35'
        WHEN age BETWEEN 36 AND 45 THEN '36-45'
        WHEN age BETWEEN 46 AND 55 THEN '46-55'
        WHEN age BETWEEN 56 AND 65 THEN '56-65'
    END AS age_group,
    count(transaction_id) as Total_transaction
from combined_analysis
where age between 18 and 65
group by age_group
order by Total_transaction desc;

/*Q9.Calculate the total sales per month and the running total of sales over time? */
select
     order_date,
     total_sales,
     sum(total_sales) over (partition by order_date order by order_date) as running_total_sales
from 
(
select
    date_format(transaction_date,'%Y-%m') as order_date,
    sum(net_amount)as total_sales
from combined_analysis
where transaction_date is not null
group by date_format(transaction_date,'%Y-%m')
)t;
    
/*Q10.Which existing customer segment contriutes the highest revenue?*/
select customer_segment,
       round(sum(net_amount),0) as total_revenue
from combined_analysis
group by customer_segment
order by total_revenue desc;

/*Q11.Which product category has the highest total quantity sold?*/
select category,
       sum(quantity) as sold_quantity
from combined_analysis
group by category
order by sold_quantity desc;

/*Q12.How much each customer spent in total?*/
select customer_id,
	  sum(net_amount) as total_spent
from combined_analysis
group by customer_id
order by total_spent desc;

/*Q13.When did each customer make their last purchase ?*/
select customer_id,
	max(transaction_date) as last_purchase_date,
    datediff('2026-03-31',max(transaction_date)) as days_since_last_purchase
from combined_analysis
group by customer_id
order by days_since_last_purchase desc;

/*Q14.Which customer have reduced their purchase frequency over time?*/
WITH monthly_purchases AS (
    SELECT
        customer_id,
        DATE_FORMAT(transaction_date, '%Y-%m') AS purchase_month,
        COUNT(transaction_id) AS total_purchases
    FROM transactions
    GROUP BY customer_id, DATE_FORMAT(transaction_date, '%Y-%m')
),
purchase_comparison AS (
    SELECT
        customer_id,
        purchase_month,
        total_purchases,
        LAG(total_purchases) OVER (
            PARTITION BY customer_id
            ORDER BY purchase_month
        ) AS previous_purchases
    FROM monthly_purchases
)
SELECT
    customer_id,
    purchase_month,
    previous_purchases,
    total_purchases AS current_purchases
FROM purchase_comparison
WHERE total_purchases < previous_purchases;

/*Q15.How many unique customers have reduced their purchase frequency month over month? */
WITH monthly_purchases AS (
    SELECT
        customer_id,
        DATE_FORMAT(transaction_date, '%Y-%m') AS purchase_month,
        COUNT(transaction_id) AS total_purchases
    FROM transactions
    GROUP BY customer_id, DATE_FORMAT(transaction_date, '%Y-%m')
),

purchase_comparison AS (
    SELECT
        customer_id,
        purchase_month,
        total_purchases,
        LAG(total_purchases) OVER (
            PARTITION BY customer_id
            ORDER BY purchase_month
        ) AS previous_purchases
    FROM monthly_purchases
)

SELECT
    COUNT(DISTINCT customer_id) AS unique_customers
FROM purchase_comparison
WHERE total_purchases < previous_purchases;

/*Q16.Which customer are at risk of churning?*/
select customer_id,
       max(transaction_date)as last_purchase_date,
       datediff('2026-03-31',max(transaction_date)) as days_since_last_purchase
from combined_analysis
group by customer_id
having  days_since_last_purchase between 60 AND 90
order by days_since_last_purchase desc;

/*Q17.Which customer segment has the highest churn rate ?*/
WITH customer_last_purchase AS (
    SELECT
        customer_id,
        customer_segment,
        MAX(transaction_date) AS last_purchase_date
    FROM combined_analysis
    GROUP BY customer_id, customer_segment
),

customer_churn AS (
    SELECT
        customer_id,
        customer_segment,
        CASE
            WHEN DATEDIFF(
                (SELECT MAX(transaction_date) FROM combined_analysis),
                last_purchase_date
            ) > 90
            THEN 1
            ELSE 0
        END AS churn_status
    FROM customer_last_purchase
)

SELECT
    customer_segment,
    COUNT(*) AS total_customers,
    SUM(churn_status) AS churned_customers,
    ROUND(
        SUM(churn_status) * 100.0 / COUNT(*), 2
    ) AS churn_rate
FROM customer_churn
GROUP BY customer_segment
ORDER BY churn_rate DESC;

/*Q18.How many customer have become inactive over time?*/
SELECT
    COUNT(DISTINCT customer_id) AS inactive_customers
FROM (
    SELECT
        customer_id,
        MAX(transaction_date) AS last_purchase_date
    FROM combined_analysis
    GROUP BY customer_id
) AS customer_activity
WHERE DATEDIFF(
    (SELECT MAX(transaction_date) FROM combined_analysis),
    last_purchase_date
) > 90;

/*Q19.How much revenue is lost due to inactive customers?*/
WITH customer_activity AS (
    SELECT
        customer_id,
        MAX(transaction_date) AS last_purchase_date
    FROM combined_analysis
    GROUP BY customer_id
),

inactive_customers AS (
    SELECT customer_id
    FROM customer_activity
    WHERE DATEDIFF(
        (SELECT MAX(transaction_date) FROM combined_analysis),
        last_purchase_date
    ) > 90
)

SELECT
    ROUND(SUM(net_amount), 2) AS revenue_at_risk
FROM combined_analysis
WHERE customer_id IN (
    SELECT customer_id
    FROM inactive_customers
);

/*Q20.Which acquistion channel has the highest number of inactive customer?*/
WITH customer_activity AS (
    SELECT
        customer_id,
        acquisition_channel,
        MAX(transaction_date) AS last_purchase_date
    FROM combined_analysis
    GROUP BY customer_id, acquisition_channel
),

inactive_customers AS (
    SELECT
        customer_id,
        acquisition_channel
    FROM customer_activity
    WHERE DATEDIFF(
        (SELECT MAX(transaction_date) FROM combined_analysis),
        last_purchase_date
    ) > 90
)

SELECT
    acquisition_channel,
    COUNT(DISTINCT customer_id) AS inactive_customers
FROM inactive_customers
GROUP BY acquisition_channel
ORDER BY inactive_customers DESC;

/*Q21. Analyze the yearly performance of product category by comparing their sales to both the 
average sales performance of the product category and the previous year's sales?*/
WITH yearly_product_sales AS (
select
     year(transaction_date)as order_year,
     category,
     round(sum(net_amount),0) as current_sales
from combined_analysis
where transaction_date is not null
group by 
         year(transaction_date),
		 category
)
select order_year,
	   category,
       current_sales,
       round(avg(current_sales) over(partition by category),0) as avg_sales,
       current_sales-round(avg(current_sales) over(partition by category),0)as diff_avg,
       case when current_sales-round(avg(current_sales) over(partition by category),0)>0 then 'Above Avg'
	        when current_sales-round(avg(current_sales) over(partition by category),0)<0 then 'Below Avg'
            else 'Avg'
	   end avg_change,
-- Year over year analysis
       lag(current_sales) over(partition by category order by order_year)as py_sales,
       current_sales -lag(current_sales) over(partition by category order by order_year)as diff_py,
       case when current_sales-lag(current_sales) over(partition by category order by order_year)>0 then 'Increase'
	        when current_sales-lag(current_sales) over(partition by category order by order_year)<0 then 'Decrease'
            else 'No change'
	   end py_change
from yearly_product_sales
order by category, order_year;

/*Q22.Segment products into cost ranges and count how many products fall into each segment?*/
With product_segment as(
select distinct product_id,
       cost,
       case when cost<100 then 'Below 100'
            when cost between 100 and 500 then '100-500'
            when cost between 500 and 1000 then '500-1000'
            else 'Above 1000'
	  End cost_range
from combined_analysis
where product_id is not null )

select cost_range,
       count(product_id) as total_product
from product_segment
group by cost_range
order by total_product desc;

/*Q23.Group customers into three segments based on their spending behaviour:
 -VIP:Customers with at least 12 month of history and spending more than 491993 .
 -Regular:Customers with at least 12 months of history but spending 491993 or less.
 -New:Customers with a lifespan less than 12 months.
And find the total number of customers by each group */
With customer_spending as(
select customer_id,
       round(sum(net_amount),0)as total_spending,
       min(transaction_date)as first_order,
       max(transaction_date)as last_order,
       timestampdiff(month,min(transaction_date),max(transaction_date))as lifespan
from combined_analysis
where net_amount is not null
group by customer_id
)
select customer_segment,
       count(customer_id) as total_customers
from (
       select customer_id,
       CASE
            WHEN lifespan >= 12 AND total_spending >491993 THEN 'VIP'
            WHEN lifespan >= 12 AND total_spending <=491993  THEN 'Regular'
            WHEN lifespan <12 THEN 'New'
	   END AS customer_segment
       from customer_spending )t
group by customer_segment
order by total_customers desc;

/*RFM ANALYSIS*/

CREATE VIEW RFM_RESULT AS
WITH RFM AS (
    SELECT
        customer_id,

        -- Recency
        DATEDIFF(
            (SELECT MAX(transaction_date)
             FROM combined_analysis),
            MAX(transaction_date)
        ) AS Recency,

        -- Frequency
        COUNT(DISTINCT transaction_id) AS Frequency,

        -- Monetary
        SUM(net_amount) AS Monetary

    FROM combined_analysis

    WHERE customer_id IS NOT NULL
      AND transaction_date IS NOT NULL
      AND net_amount IS NOT NULL

    GROUP BY customer_id
),

Scores AS (
    SELECT *,
        6 - NTILE(5) OVER (ORDER BY Recency ASC) AS R_Score,

        6 - NTILE(5) OVER (ORDER BY Frequency DESC) AS F_Score,

        6 - NTILE(5) OVER (ORDER BY Monetary DESC) AS M_Score

    FROM RFM
),

RFM_Final AS (
    SELECT *,
        CONCAT(R_Score, F_Score, M_Score) AS RFM_Score
    FROM Scores
)

SELECT
    customer_id,
    Recency,
    Frequency,
    ROUND(Monetary, 2) AS Monetary,
    R_Score,
    F_Score,
    M_Score,
    RFM_Score,

    CASE
        WHEN R_Score >= 4
         AND F_Score >= 4
         AND M_Score >= 4
            THEN 'Champions'

        WHEN R_Score >= 3
         AND F_Score >= 4
            THEN 'Loyal Customers'

        WHEN R_Score >= 4
         AND F_Score BETWEEN 2 AND 3
            THEN 'Potential Loyalists'

        WHEN R_Score = 5
         AND F_Score = 1
            THEN 'New Customers'

        WHEN R_Score <= 2
         AND F_Score >= 3
         AND M_Score >= 3
            THEN 'At Risk'

        WHEN R_Score <= 2
         AND F_Score <= 2
            THEN 'Hibernating'

        ELSE 'Needs Attention'

    END AS Customer_RFM_Segment

FROM RFM_Final

ORDER BY R_Score DESC, F_Score DESC, M_Score DESC;

SELECT * FROM RFM_RESULT;
/*Segment wise customer count*/
SELECT
    Customer_RFM_Segment,
    COUNT(*) AS Total_Customers
FROM RFM_Result
GROUP BY Customer_RFM_Segment
ORDER BY Total_Customers DESC;

/*Revenue by segment*/
SELECT
    Customer_RFM_Segment,
    SUM(Monetary) AS Total_Revenue
FROM RFM_Result
GROUP BY Customer_RFM_Segment
ORDER BY Total_Revenue DESC;

SELECT COUNT(DISTINCT customer_id)
FROM RFM_Result;


/*Customer segmented by spending behaviour*/
WITH customer_spending AS (
    SELECT
        customer_id,
        ROUND(SUM(net_amount), 0) AS total_spending,
        MIN(transaction_date) AS first_order,
        MAX(transaction_date) AS last_order,
        TIMESTAMPDIFF(
            MONTH,
            MIN(transaction_date),
            MAX(transaction_date)
        ) AS lifespan
    FROM combined_analysis
    WHERE net_amount IS NOT NULL
    GROUP BY customer_id
)

SELECT
    customer_id,
    total_spending,
    first_order,
    last_order,
    lifespan,

    CASE
        WHEN lifespan >= 12 AND total_spending > 491993
            THEN 'VIP'

        WHEN lifespan >= 12 AND total_spending <= 491993
            THEN 'Regular'

        WHEN lifespan < 12
            THEN 'New'
    END AS customer_segment

FROM customer_spending;

/*churn customer by location*/
SELECT
    location,
    COUNT(DISTINCT customer_id) AS churned_customers
FROM (
    SELECT
        customer_id,
        location,
        DATEDIFF(
            '2026-03-31',
            MAX(transaction_date)
        ) AS days_since_last_purchase
    FROM combined_analysis
    GROUP BY customer_id, location
) AS customer_summary
WHERE days_since_last_purchase > 90
GROUP BY location
ORDER BY churned_customers DESC;

/*Customer churn trend over time*/
SELECT
    DATE_FORMAT(last_purchase_date, '%Y-%m') AS churn_month,
    COUNT(*) AS churned_customers
FROM (
    SELECT
        customer_id,
        MAX(transaction_date) AS last_purchase_date,
        DATEDIFF(
            '2026-03-31',
            MAX(transaction_date)
        ) AS days_since_last_purchase
    FROM combined_analysis
    GROUP BY customer_id
) AS customer_summary
WHERE days_since_last_purchase > 90
GROUP BY churn_month
ORDER BY churn_month;

