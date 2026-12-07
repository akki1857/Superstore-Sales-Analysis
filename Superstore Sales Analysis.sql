select * from Orders$

--Q1 Find the top 5 customers based on total sales.

select top 5 [Customer ID],[Customer Name],SUM(Sales) as total_sales,
ROW_NUMBER() over (order by sum(sales) desc) as ranking
from Orders$
group by [Customer ID],[Customer Name]

--Q2 Find the top-selling product in each category.

with cte as(
			select [Product Name],Category,SUM(Sales) as total_sales,
			DENSE_RANK() over (partition by category order by sum(sales) desc) as rn
			from Orders$
			group by [Product Name],Category
	   )

select * from cte
where rn=1

--Q3 Display the total sales, total profit, and total quantity for each region.

select region,round(SUM(sales),2) as total_sales,
              round(SUM(Profit),2) as toatl_profit,
			  SUM(Quantity) as toatl_quantity
from Orders$
group by Region

--Q4 Find the subcategory contributing the highest profit.

select [Sub-Category],SUM(Profit),
ROW_NUMBER() over (order by sum(profit) desc)
from Orders$
group by [Sub-Category]

--Q5 Find the average discount given in each ship mode.

select [Ship Mode],AVG(Discount)
from Orders$
group by [Ship Mode]

-- Q6. Calculate monthly sales for every year.

select MONTH([Order Date])as month_,YEAR([Order Date]) as year_,SUM(sales) as sales
from Orders$
group by YEAR([Order Date]),MONTH([Order Date])
order by year_,month_

-- 7. Find the month with the highest sales.

with cte as (select month([Order Date]) as mon_ ,
       year([Order Date]) as year_ ,
       sum(Sales) as total_sales,
rank() over (partition by year([order date]) order by sum(sales) desc) as rn
from Orders$
group by YEAR([Order Date]),MONTH([Order Date]))

select * from cte
where rn = 1

-- 8. Find customers who placed their first order in 2022.

--METHOD 1
select [Customer Name],MIN([Order Date]) as first_order
from Orders$
group by [Customer Name]
having YEAR(MIN([Order Date]))='2016'

--METHOD 2
WITH cte AS
(
    SELECT
        [Customer Name],
        MIN([Order Date]) AS First_Order_Date
    FROM Orders$
    GROUP BY [Customer Name]
)

SELECT *
FROM cte
WHERE YEAR(First_Order_Date) = 2016;

--9. Calculate Year-over-Year (YoY) sales growth.

with cte as (
select YEAR([Order Date]) as year_,
       sum(sales) as total_sales
from Orders$
group by YEAR([Order Date])
)
select * ,
LAG(total_sales) over (order by year_) as previous_year,
format (
(
    (total_sales-LAG(total_sales) over (order by year_))*1.0
)
/LAG(total_sales) over (order by year_),'p') as YOY
from cte

--10. Find the number of new customers acquired each year.

WITH CTE AS(
SELECT [Customer Name],
       MIN([Order Date]) AS FIRST_ORDER
FROM Orders$
GROUP BY [Customer Name])

SELECT YEAR(FIRST_ORDER) AS ORDER_YEAR,
COUNT(*) AS NEW_CUSTOMER
FROM CTE
GROUP BY YEAR(FIRST_ORDER)
ORDER BY ORDER_YEAR

-- 11. Find the top 3 products by sales in each category.

WITH CTE AS (SELECT [Product Name] AS PRODUCT_NAME,Category AS CATEG,SUM(Sales) AS TOTAL_SALES,
RANK() OVER (PARTITION BY CATEGORY ORDER BY SUM(SALES)) AS RN
FROM Orders$
GROUP BY Category,[Product Name]
)

SELECT *
FROM CTE
WHERE RN=1 OR RN=2 OR RN=3

--12. Rank customers based on total profit within each region.

select [Customer Name],Region,SUM(Profit) as total_profit,
rank() over (partition by region order by sum(profit) desc) as ranking
from Orders$
group by [Customer Name],Region

--13. Find the second highest sale in every state.

with cte as(
select State,City,SUM(Sales) as total_sales,
rank() over (partition by state order by sum(sales) desc) as rank
from Orders$ 
group by state,City)

select * from cte
where RANK=2

--14. Display the running total of sales by order date.
select [Order Date],
SUM(sales) over (order by [order date] 
                 rows between unbounded preceding and current row) as running_total
from Orders$

select [Order Date],SUM(Sales) from Orders$
group by [Order Date]
order by [Order Date]

--15. Calculate the cumulative profit for each customer.

select [Customer Name],
SUM(Profit) over (order by [customer name]
                  rows between unbounded preceding and current row)
from Orders$

select [Customer Name],SUM(Profit) from Orders$
group by [Customer Name]
order by [Customer Name]

-- 16. Find customers whose total sales are above the average customer sales.

WITH CTE AS (
 SELECT [Customer Name],SUM(Sales) AS TOTAL_SALES
 FROM Orders$
 GROUP BY [Customer Name]
)

SELECT *
FROM CTE
WHERE TOTAL_SALES >(
 SELECT AVG(TOTAL_SALES)
 FROM CTE
)

--17. Find the category having maximum average profit.

with cte as
(
select Category,
AVG(profit) as avg_profit
from Orders$
group by Category
)

select * from 
(
select *,
DENSE_RANK() over (Order by avg_profit desc) as rn
from cte
) t
where rn=1


--18. Find customers who have ordered from all categories.

WITH CTE AS(
select [Customer Name],
count(distinct Category) as category_count
from Orders$
group by [Customer Name]
)
SELECT * FROM CTE
WHERE Category_Count =
(
    SELECT COUNT(DISTINCT Category)
    FROM Orders$
);

--19. Find the top-performing state in each region.
with cte as(
select 
State,Region,SUM(Sales) as total_sales
from Orders$
group by Region,State
)

select * from
(
select *,
RANK() over (PARTITION by region order by total_sales desc) as rn
from cte
) t
where rn=1

--20. Find the percentage contribution of each subcategory to total sales.

with cte as(
select [Sub-Category],SUM(Sales) as ts_sc
from Orders$
group by [Sub-Category])

select [Sub-Category],ts_sc,
ROUND(ts_sc*100.0/
      (select SUM(ts_sc) from cte),2) as perc_contribution
from cte
order by perc_contribution desc

--22. Identify customers who made more than 5 orders but generated less than ₹1000 profit.

select [Customer Name],COUNT([Order ID]) as count_order,SUM(Profit) as total_profit
from Orders$
group by [Customer Name]
having COUNT([Order ID])>5
and SUM(Profit)<1000

--23. Find the most profitable customer in every state.

with cte as (select [Customer Name],State,SUM(Profit) as total_profit,
RANK() over (partition by state order by sum(profit) desc) as rn
from Orders$
group by [Customer Name],State)

select * from cte
where rn=1

--24. Find products whose average selling price is higher than the overall average.

select [Product Name],AVG(Sales) as avg_sp
from Orders$
group by [Product Name]
having AVG(Sales)>(select AVG(sales) from Orders$)
order by AVG(Sales) desc

--25. Find customers who have never placed an order with a discount greater than 20%.

select [Customer Name],MAX(Discount)
from Orders$
group by [Customer Name]
having max(Discount)<= 0.20

--26. Find customer names that: start with a vowel and end with a vowel

select [Customer Name]
from Orders$
where [Customer Name] like '[aeiou]%[aeiou]'

--27. Find the largest and shortest customer names.

select 'largest name' as type ,[Customer Name] from ( 
select top 1 [customer name]
from Orders$
order by LEN([Customer Name]) desc
)t
union
select 'shortest name' as type ,[Customer Name] from ( 
select top 1 [customer name]
from Orders$
order by LEN([Customer Name]) asc
)t

--28. Find customers whose last name starts with S.

select [Customer Name] from Orders$
where [Customer Name] like '% s%'

--29. Extract the first name and last name from Customer Name.

select [customer name],
left([Customer Name],
     charindex(' ',[customer name])-1) as first_name,
right([Customer Name],
     charindex(' ',REVERSE([customer name]))-1) as last_name
from Orders$
    
SELECT
    [Customer Name],

    LEFT([Customer Name],
         CHARINDEX(' ', [Customer Name]) - 1) AS First_Name,

    RIGHT([Customer Name],
          CHARINDEX(' ', REVERSE([Customer Name])) - 1) AS Last_Name

FROM Orders$;

SELECT
    distinct [Customer Name],

    CASE
        WHEN CHARINDEX(' ', [Customer Name]) > 0
        THEN LEFT([Customer Name], CHARINDEX(' ', [Customer Name]) - 1)
        ELSE [Customer Name]
    END AS First_Name,

    CASE
        WHEN CHARINDEX(' ', [Customer Name]) > 0
        THEN RIGHT([Customer Name], CHARINDEX(' ', REVERSE([Customer Name])) - 1)
        ELSE NULL
    END AS Last_Name

FROM Orders$;

--30. Count how many customers have duplicate first names.

select first_name,COUNT(*) as cust_count
from (
select case 
when CHARINDEX('',[customer name]) > 0
then LEFT([Customer Name],CHARINDEX('',[customer name])-1)
else [Customer Name]
end as first_name
from Orders$
) as t
group by first_name
having COUNT(*) >1
order by cust_count desc


--31. Find customers whose current order sales are greater than their previous order sales.
with cte as(
select [Customer Name],Sales as current_sales,[Order Date] as orderdate ,
lag(Sales) over (partition by [customer name] order by [order date]) as previous_sales
from Orders$)
select * from cte
where current_sales>previous_sales

--32. Find consecutive orders placed within 3 days by the same customer.

with cte as(
select distinct[Order ID],[Customer ID],[Order Date],
lag([Order Date]) over (partition by [customer id] order by [order date]) as prev_ord_date
from Orders$)

select * ,
DATEDIFF(day,prev_ord_date,[Order Date])
from cte
where DATEDIFF(day,prev_ord_date,[Order Date]) <= 3

--33. Find the longest gap between two consecutive orders for every customer.

with t1 as(
select [Customer Name],[Order Date],[Order ID],
lag([Order date]) over (partition by [customer name] order by [order date]) as prev_order
from Orders$),

t2 as(
select [customer name] ,
DATEDIFF(DAY,prev_order,[Order Date]) as gap
from t1)

select [Customer Name],MAX(gap) as longest_gap
from t2
group by [Customer Name]
order by longest_gap desc

--35. Find customers who purchased in 2022 but not in 2023.

select distinct
[Customer ID]
from Orders$
where year([Order Date])=2015
and [Customer ID] not in
(
select [Customer ID]
from Orders$
where YEAR([Order Date])=2016
)

SELECT DISTINCT
    o1.[Customer ID],
    o1.[Customer Name]
FROM Orders$ o1
WHERE YEAR(o1.[Order Date]) = 2015
AND NOT EXISTS
(
    SELECT 1
    FROM Orders$ o2
    WHERE o1.[Customer ID] = o2.[Customer ID]
      AND YEAR(o2.[Order Date]) = 2016
)

SELECT DISTINCT
    [Customer ID],
    [Customer Name]
FROM Orders$
WHERE YEAR([Order Date]) = 2015
AND [Customer ID] NOT IN
(
    SELECT [Customer ID]
    FROM Orders$
    WHERE YEAR([Order Date]) = 2016
);

--41. Calculate running average sales by month.
with cte as(
select YEAR([Order date]) as order_year,
       MONTH([Order Date]) as order_month,
	   SUM(Sales) as monthly_sales
from Orders$
group by YEAR([Order date]) ,  MONTH([Order Date]))

select *,
AVG(monthly_sales) over (order by order_year,order_month
                         rows between unbounded preceding and current row) as running_avg_sales
from cte
order by order_year,order_month

WITH MonthlySales AS
(
    SELECT
        YEAR([Order Date]) AS Order_Year,
        MONTH([Order Date]) AS Order_Month,
        SUM(Sales) AS Monthly_Sales
    FROM Orders$
    GROUP BY
        YEAR([Order Date]),
        MONTH([Order Date])
)
SELECT
    Order_Year,
    Order_Month,
    Monthly_Sales,
    AVG(Monthly_Sales * 1.0) OVER
    (
        ORDER BY Order_Year, Order_Month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS Running_Average_Sales
FROM MonthlySales
ORDER BY
    Order_Year,
    Order_Month;

