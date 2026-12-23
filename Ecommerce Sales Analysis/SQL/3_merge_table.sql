CREATE TABLE combined_analysis AS
SELECT
    c.customer_id,
    c.sign_up_date,
    c.customer_segment,
    c.location,
    c.acquisition_channel,
    c.age,
    c.gender,
    t.transaction_id,
    t.transaction_date,
    t.product_id,
    t.quantity,
    t.price as transaction_price,
    t.discount,
    p.category,
    p.cost,
    p.launch_date,
    p.price as product_price
FROM customers c
LEFT JOIN transactions t
    ON c.customer_id = t.customer_id
LEFT JOIN products p
    ON t.product_id = p.product_id;
    
    select * from combined_analysis;
    select count(distinct customer_id)
    from combined_analysis;
    
    select count(distinct transaction_id)
    from combined_analysis;
    
    select c.customer_id
    from customers c
    left join combined_analysis cb
    on c.customer_id=cb.customer_id
    where cb.customer_id is null;
    
    select t.transaction_id
    from transactions t
    left join combined_analysis cb
    on t.transaction_id = cb.transaction_id
    where cb.transaction_id is null;
    
    select t.transaction_id, t.product_id
    from transactions t
    left join combined_analysis cb
    on t.transaction_id = cb.transaction_id
    where cb.product_id is null
	 or cb.product_id <> t.product_id;
     
     select c.customer_id,
            t.transaction_id,
            t.product_id
	from customers c
    left join transactions t
    on c.customer_id=t.customer_id
    where t.transaction_id is null;
    
    select distinct i.customer_id,t.transaction_id
    from interactions i
    left join transactions t
    on i.customer_id=t.customer_id
    where t.customer_id is null
    limit 3000;