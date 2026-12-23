create table customers (
             customer_id varchar (20) primary key,
             sign_up_date datetime ,
             customer_segment varchar (50),
             location varchar (100),
             acquisition_channel varchar(50),
             age int,
             gender varchar(20)
	);


create table products (
               product_id varchar (20) primary key,
               category varchar(20),
               price int,
               cost decimal (10,2),
               launch_date datetime
);
create table transactions (
               transaction_id int primary key,
               customer_id varchar (20),
               product_id varchar (20),
               transaction_date datetime,
               quantity int,
               price int,
               discount decimal (10,2),
               foreign key (customer_id) references customers(customer_id),
               foreign key (product_id) references products(product_id)
);
   select count(*)
   from shopping.customers;
   
   alter table customers
   modify column sign_up_date varchar(20);
   select customer_id,
          str_to_date(sign_up_date,'%d-%m-%Y')AS sign_up_date
from shopping.customers;

create table customers_cleaned (
             customer_id varchar (20) primary key,
             sign_up_date date ,
             customer_segment varchar (50),
             location varchar (100),
             acquisition_channel varchar(50),
             age int,
             gender varchar(20)
	);
insert into customers_cleaned
select customer_id,
       str_to_date(sign_up_date,'%d-%m-%Y'),
       customer_segment,
       location,
       acquisition_channel,
       age,
       gender
from shopping.customers;

ALTER TABLE combined_analysis
ADD COLUMN gross_amount DECIMAL(12,2);

UPDATE combined_analysis
SET gross_amount = transaction_price * quantity;


ALTER TABLE combined_analysis
ADD COLUMN net_amount DECIMAL(12,2);

UPDATE combined_analysis
SET net_amount =
    transaction_price * quantity * (1 - discount);
    
