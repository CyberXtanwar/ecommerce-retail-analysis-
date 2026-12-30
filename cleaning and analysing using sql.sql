create database ecommerce;
use ecommerce;


-- -----------------basic data cleaning 
select * from sales
limit 15;

describe sales;
set sql_safe_updates = 0

update sales
set OrderDate= str_to_date(OrderDate,'%m/%d/%Y');

alter table sales 
modify column OrderDate date ;
set sql_safe_updates = 1


-- ---------finding dups 
with dups as(select*,
Row_Number() over(partition by OrderID) as row_num
from sales)

-- select * from dups
-- where row_num >1

select * from dups
where OrderId in (select OrderId
					from dups
					where row_num >1)
order by OrderId;

-- add primary key 
alter table sales
add column row_id  int auto_increment primary key;


-- delete dups 
with dups as(
select row_id, 
row_number() over(partition by OrderId) as row_num 
from sales )
delete from sales 
where row_id in (select row_id from dups where row_num >1);

set sql_safe_updates =1


-- ------- finding missing values 

select * from sales
where OrderID is null;

select * from sales
where ReviewScore is null;


--   checking invalid data 
select * from sales 
where Quantity <1
or 
unitprice <1
or 
DiscountPercent <0;

select *
from sales 
where round(UnitPrice*Quantity,3) !=TotalAmount;


select round(round(TotalAmount*DiscountPercent,2) /100 ,2)as calculated_discount,
DiscountAmount
from sales 
where round(TotalAmount*DiscountPercent,2) !=DiscountAmount*100;



--     ----cheking inconsistency in data 
select distinct MembershipTier
from sales ;
select distinct PaymentMethod
from sales ;
select distinct Returned
from sales ;
select distinct ProductCategory
from sales ;

select OrderDate as last_sales from sales 
order by OrderDate desc 
limit 1;

select OrderDate as first_sales from sales 
order by OrderDate 
limit 1;

describe sales;


--  ---------------------------------EDA---------

-- basic KPI 

select
round(sum(FinalAmount), 2) as revenue,
count(distinct OrderID) as total_orders,
count(distinct CustomerID) as total_customers,
round(sum(FinalAmount) / count(distinct OrderID), 2) as AOV
from sales;

-- revenue by category 
select ProductCategory, round(sum(FinalAmount),2) as revenue,
count(distinct OrderID) as total_orders,
round(sum(FinalAmount)*100/sum(sum(FinalAmount)) over(),2) as revenue_percentage
from sales
group by ProductCategory
order by revenue desc ;


-- --- analysis over time 
select
date_format(OrderDate, '%Y-%m') as y_m, 
count(distinct OrderID) as total_orders, 
round(sum(FinalAmount),2) as revenue ,
round( sum(FinalAmount)/count(distinct OrderID),2) as AOV
from sales
group by y_m
order by y_m;

select
year(OrderDate) as y, 
count(distinct OrderID) as total_orders, 
round(sum(FinalAmount),2) as revenue ,
round( sum(FinalAmount)/count(distinct OrderID),2) as AOV
from sales
group by y
order by y;

select
OrderSeason as season, 
count(distinct OrderID) as total_orders, 
round(sum(FinalAmount),2) as revenue ,
round( sum(FinalAmount)/count(distinct OrderID),2) as AOV
from sales
group by season
order by revenue;


-- growth by year

with yearly as(
select year(OrderDate)  as y,
sum(FinalAmount) as revenue 
from sales
group by y),

previous_year as (
select y,
revenue,
lag(revenue) over(order by y) as previous_revenue
from yearly
order by y)

select y,
round(revenue, 2) as revenue,
round(previous_revenue,2) as previous_revenue,
round((revenue-previous_revenue)/previous_revenue *100,2) as growth
from previous_year
order by y;


-- --------- repeated customers 
select 
CustomerID,
count(distinct OrderID) as total_orders
from sales
group by CustomerID
having total_orders >1;

select round(sum(FinalAmount),2) as revenue,
count(distinct OrderID) as total_orders,
count(distinct CustomerID) as total_customers,
round (sum(FinalAmount)/count(distinct OrderID) ,2) as AOV
from sales
where CustomerID in (select 
CustomerID
from sales
group by CustomerID
having count(distinct OrderID) >1)
order by revenue;

-- ------------ -----PaymentMethod

select PaymentMethod,
round(sum(FinalAmount),2) as revenue,
count(distinct OrderID) as total_orders,
round(sum(FinalAmount)/count(distinct OrderID),2) as AOV,
round((sum(FinalAmount)/sum(sum(FinalAmount)) over() ) *100,2) as revenue_contribution
from sales
group by PaymentMethod
order by revenue desc;


-- -------------return 
-- by category 
select 
ProductCategory ,
count(distinct OrderID ) as total_orders,
count(case when Returned = 'yes' then 1 end) as returned_orders,
round(count(case when Returned = 'yes' then 1 end)/count(distinct OrderID ) * 100 ,2)as returned_rate,
round(sum(FinalAmount) ,2) as revenue
from sales
group by ProductCategory
order by returned_rate desc;

-- by cloth subcate

select ProductSubCategory,
count(distinct OrderID ) as total_orders,
count(case when Returned = 'yes' then 1 end) as returned_orders,
round(count(case when Returned = 'yes' then 1 end)/count(distinct OrderID ) * 100 ,2)as returned_rate,
round(sum(FinalAmount) ,2) as revenue
from sales
where ProductCategory ='Clothing'
group by ProductSubCategory
order by  returned_rate desc;


-- ------------ discount 
select 
(case 
when DiscountPercent =0 then 'no_discount'
when DiscountPercent <=10 then 'low_discount'
when DiscountPercent between 11 and 20 then 'mid_discount'
when DiscountPercent >20 then 'high_discount'
end) as discount_level,
count(distinct OrderID) as total_orders,
count(case when Returned= 'yes' then 1 end) as returned_orders,
round(count(case when Returned= 'yes' then 1 end)/count(distinct OrderID)*100,2) as return_rate,
round(sum(FinalAmount),2) as revenue
from sales
group by discount_level
order by return_rate desc;

