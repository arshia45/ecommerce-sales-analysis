use shopping;
/*Data quality check*/
#null check for customer table

select count(case when customer_id is null then 1 end) as customer_id_null,
	   count(case when sign_up_date is null then 1 end) as sign_up_date_null,
       count(case when customer_segment is null then 1 end) as customer_segment_null,
       count(case when location is null then 1 end) as location_null,
       count(case when acquisition_channel is null then 1 end) as acquisition_channel_null,
       count(case when age is null then 1 end)as age_null,
       count(case when gender is null then 1 end)as gender_null
from customers;

#duplicate check for customer table
select customer_id,count(*)
from customers
group by customer_id
having count(*)>1;

# data type check for customer table
describe customers;

# invalid value check for customer table
# invalid age check
select *
from customers
where age <=0;

#future sign up date check
select *
from customers
where sign_up_date>now();

#distinct customer segment check 
select distinct customer_segment
from customers;

#distinct location check
select distinct location
from customers;

#distinct acquisition channel check 
select distinct acquisition_channel
from customers;

#null value check for product table
select count(case when product_id is null then 1 end) as product_id_null,
	   count(case when category is null then 1 end) as category_null,
       count(case when price is null then 1 end) as price_null,
       count(case when cost is null then 1 end) as cost_null,
       count(case when launch_date is null then 1 end) as launch_date_null
from products;

#duplicate check for products table
select product_id,count(*)
from products
group by  product_id
having count(*)>1;

#data tyor check for products table
describe products;

#invalid value check for product table
#empty ids check
select *
from products
where product_id='';

# distinct category check 
select distinct category
from products;

# negative price check 
select *
from products
where price <=0;

#negative cost check 
select*
from products
where cost <=0;

#cost is higher than price or not 
select *
from products
where cost > price;

#future invalid launch date check
select launch_date
from products
where launch_date >now();

# null value check for transaction table
select count(case when transaction_id is null then 1 end) as transaction_id_null,
	   count(case when customer_id is null then 1 end) as customer_id_null,
       count(case when product_id is null then 1 end) as product_id_null,
       count(case when transaction_date is null then 1 end) as transaction_date_null,
       count(case when quantity is null then 1 end) as quantity_null,
       count(case when price is null then 1 end) as price_null,
       count(case when discount is null then 1 end) as discount_null
from transactions;

#duplicate check for transaction table
select transaction_id ,count(*)
from transactions
group by  transaction_id
having count(*) >1;

#data type check for transaction table
describe transactions;

#invalid value check for transaction table
# negative quantity check
select *
from transactions
where quantity <0;

# future transaction date check 
select * 
from transactions
where transaction_date>now();

# negative price check 
select *
from transactions
where price <0;

# discount is higher tha n price or not 
select*
from transactions
where discount>price;

# customer id exist in customer table or not
select t.*
from transactions t
left join customers c
on c.customer_id = t.customer_id
where c.customer_id is null;

# product id exist in product table or not
select t.*
from transactions t
left join products p
on p.product_id = t.product_id
where p.product_id is null;

/*outliers finding*/
# outliers of transaction price
select transaction_price
from combined_analysis
where transaction_price is not null
order by transaction_price;

select transaction_price
from combined_analysis
where transaction_price <-10253.5
      or transaction_price>22710.5;
#outliers of quantity
select quantity
from combined_analysis
where quantity is not null
order by quantity;

select quantity
from combined_analysis
where quantity <-2
      or quantity>6;
      
#outliers of age
select age
from combined_analysis
order by age;

select age
from combined_analysis
where age <6
      or age>62;


# outliers of discount      
select discount
from combined_analysis
where discount is not null
order by discount;

select discount
from combined_analysis
where discount <-0.06
      or discount>0.18;
      
#outliers of cost
select cost
from combined_analysis
where cost is not null
order by cost;

select cost
from combined_analysis
where cost <-7919.09
      or cost>17319.79;
      
#outliers of gross amount
 select gross_amount
from combined_analysis
where gross_amount is not null
order by gross_amount;

select gross_amount
from combined_analysis
where gross_amount <-24404.5
      or gross_amount>50871.5;
      
#Outliers of net amount
select net_amount
from combined_analysis
where net_amount is not null
order by net_amount;

select net_amount
from combined_analysis
where net_amount <-22207.6
      or net_amount>46444.23;
     
/*Investigating transaction price outliers using statistical and business checks*/
#1 Product price verification
select
    product_id, 
   count(*)as total_transactions,
   min(product_price) as min_product_price,
   max(product_price) as max_product_price,
   min(cost) as min_cost,
   max(cost) as max_cost
from combined_analysis
group by product_id
order by max_product_price desc;

#2 High price transaction
SELECT
    product_id,
    COUNT(*) AS total_high_price_transactions,
    MIN(transaction_price) AS min_price,
    MAX(transaction_price) AS max_price,
    MIN(cost) AS min_cost,
    MAX(cost) AS max_cost
FROM combined_analysis
WHERE transaction_price > 30000
GROUP BY product_id
ORDER BY total_high_price_transactions DESC;

-- Verify high product prices against the original combined dataset
select distinct product_id,product_price
from combined_analysis
where product_price >30000
group by product_id,product_price
order by product_price desc;

#3 Product wise price consistency
SELECT
    product_id,
    COUNT(DISTINCT product_price) AS different_prices,
    MIN(product_price) AS min_price,
    MAX(product_price) AS max_price
FROM combined_analysis
GROUP BY product_id
HAVING COUNT(DISTINCT product_price) > 1;  

#4 Cost and Selling price relationship
SELECT
    product_id,
    product_price,
    cost,
    product_price - cost AS profit_per_unit
FROM combined_analysis
WHERE product_price <= cost;

/*Investigating discount outliers using statistical and business checks*/
-- Check minimum and maximum discount for each product
SELECT
    product_id,
    COUNT(*) AS total_transactions,
    MIN(discount) AS min_discount,
    MAX(discount) AS max_discount
FROM combined_analysis
GROUP BY product_id
ORDER BY max_discount DESC;

-- Identify unusually high discount transactions
SELECT *
FROM combined_analysis
WHERE discount > 0.18
ORDER BY discount DESC;

-- Analyze high discount transactions product-wise
SELECT
    product_id,
    COUNT(*) AS total_high_discount_transactions,
    MIN(discount) AS min_discount,
    MAX(discount) AS max_discount
FROM combined_analysis
WHERE discount > 0.18
GROUP BY product_id
ORDER BY total_high_discount_transactions DESC;

-- Verify high discounts against the original combined dataset
SELECT
    product_id,
    discount,
    COUNT(*) AS total_transactions
FROM combined_analysis
WHERE discount > 0.18
GROUP BY product_id, discount
ORDER BY discount DESC;

/*Investigating discount outliers using statistical and business checks*/
-- Check minimum and maximum cost for each product
SELECT
    product_id,
    COUNT(*) AS total_transactions,
    MIN(cost) AS min_cost,
    MAX(cost) AS max_cost
FROM combined_analysis
GROUP BY product_id
ORDER BY max_cost DESC;

-- Identify transactions where cost exceeds the IQR upper limit
SELECT
    product_id,
    cost,
    COUNT(*) AS total_transactions
FROM combined_analysis
WHERE cost > 17319.79
GROUP BY product_id, cost
ORDER BY cost DESC;

/*Investigating gross amount outliers using statistical and business checks*/
-- Check minimum and maximum gross amount for each product
SELECT
    product_id,
    COUNT(*) AS total_transactions,
    MIN(gross_amount) AS min_gross_amount,
    MAX(gross_amount) AS max_gross_amount
FROM combined_analysis
GROUP BY product_id
ORDER BY max_gross_amount DESC;

-- Identify transactions where gross amount exceeds the IQR upper limit
SELECT
    product_id,
    transaction_price,
    quantity,
    gross_amount
FROM combined_analysis
WHERE gross_amount > 50871.5
ORDER BY gross_amount DESC;

-- Check how frequently high gross amounts occur for each product
SELECT
    product_id,
    COUNT(*) AS high_gross_transactions,
    MIN(gross_amount) AS min_gross_amount,
    MAX(gross_amount) AS max_gross_amount
FROM combined_analysis
WHERE gross_amount > 50871.5
GROUP BY product_id
ORDER BY high_gross_transactions DESC;

-- Verify whether gross amount is correctly calculated
SELECT
    product_id,
    transaction_price,
    quantity,
    gross_amount,
    (transaction_price * quantity) AS calculated_gross_amount
FROM combined_analysis
WHERE gross_amount > 50871.5
ORDER BY gross_amount DESC;

/*Investigating gross amount outliers using statistical and business checks*/
-- Check minimum and maximum net amount for each product
SELECT
    product_id,
    COUNT(*) AS total_transactions,
    MIN(net_amount) AS min_net_amount,
    MAX(net_amount) AS max_net_amount
FROM combined_analysis
GROUP BY product_id
ORDER BY max_net_amount DESC;

-- Identify transactions where net amount exceeds the IQR upper limit
SELECT
    product_id,
    gross_amount,
    discount,
    net_amount
FROM combined_analysis
WHERE net_amount > 46444.23
ORDER BY net_amount DESC;

-- Check how frequently high net amounts occur for each product
SELECT
    product_id,
    COUNT(*) AS high_net_transactions,
    MIN(net_amount) AS min_net_amount,
    MAX(net_amount) AS max_net_amount
FROM combined_analysis
WHERE net_amount > 46444.23
GROUP BY product_id
ORDER BY high_net_transactions DESC;

-- Verify whether net amount is correctly calculated
SELECT
    product_id,
    gross_amount,
    discount,
    net_amount,
    (gross_amount * (1 - discount)) AS calculated_net_amount
FROM combined_analysis
WHERE net_amount > 46444.23
ORDER BY net_amount DESC;