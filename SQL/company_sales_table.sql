DROP TABLE IF EXISTS company_sales;
CREATE TABLE company_sales (
    order_id INT PRIMARY KEY,
    customer VARCHAR(50),
    order_date DATE,
    product VARCHAR(50),
    city VARCHAR(30),
    sales DECIMAL(10,2),
    cost DECIMAL(10,2),
    status VARCHAR(20)
);
INSERT INTO company_sales VALUES
(1,'Ali','2026-01-05','Laptop','Baku',2400,1900,'Completed'),
(2,'Leyla','2026-01-08','Phone','Ganja',1800,1300,'Completed'),
(3,'Murad','2026-01-12','Headphones','Baku',450,280,'Completed'),
(4,'Nigar','2026-01-18','Tablet','Sumqayit',900,720,'Completed'),
(5,'Kamran','2026-01-25','Laptop','Ganja',2200,1800,'Cancelled'),
(6,'Aysel','2026-02-03','Phone','Baku',2100,1500,'Completed'),
(7,'Elvin','2026-02-07','Laptop','Baku',2600,2000,'Completed'),
(8,'Sabina','2026-02-14','Tablet','Ganja',1100,850,'Completed'),
(9,'Turan','2026-02-20','Headphones','Sumqayit',500,320,'Completed'),
(10,'Ali','2026-02-28','Phone','Baku',1700,1250,'Completed'),

(11,'Leyla','2026-03-04','Laptop','Ganja',2500,1950,'Completed'),
(12,'Murad','2026-03-09','Tablet','Baku',1000,800,'Cancelled'),
(13,'Nigar','2026-03-15','Phone','Sumqayit',1900,1450,'Completed'),
(14,'Kamran','2026-03-21','Headphones','Ganja',600,400,'Completed'),
(15,'Aysel','2026-03-29','Laptop','Baku',2800,2150,'Completed'),
(16,'Elvin','2026-04-02','Phone','Baku',2300,1800,'Completed'),
(17,'Sabina','2026-04-08','Laptop','Ganja',2100,1700,'Completed'),
(18,'Turan','2026-04-16','Tablet','Sumqayit',950,760,'Completed'),
(19,'Ali','2026-04-23','Laptop','Baku',3000,2300,'Completed'),
(20,'Leyla','2026-04-29','Phone','Ganja',1600,1200,'Cancelled'),

(21,'Murad','2026-05-03','Headphones','Baku',700,450,'Completed'),
(22,'Nigar','2026-05-10','Laptop','Sumqayit',1900,1700,'Completed'),
(23,'Kamran','2026-05-17','Phone','Ganja',2000,1550,'Completed'),
(24,'Aysel','2026-05-24','Tablet','Baku',1200,900,'Completed'),
(25,'Elvin','2026-05-30','Laptop','Baku',3200,2500,'Completed'),
(26,'Sabina','2026-06-05','Phone','Ganja',2200,1750,'Completed'),
(27,'Turan','2026-06-12','Laptop','Sumqayit',2300,1900,'Completed'),
(28,'Ali','2026-06-18','Tablet','Baku',1300,1050,'Completed'),
(29,'Leyla','2026-06-25','Headphones','Ganja',650,500,'Completed'),
(30,'Murad','2026-06-29','Laptop','Baku',2700,2100,'Cancelled');
--1.High-Revenue Customers with Profit Margin Above 20% and Total Sales Above 3000
SELECT 
     customer,
	 SUM(sales) AS total_sales
FROM company_sales
GROUP BY customer
HAVING SUM(sales)>3000 AND (SUM(sales)-SUM(cost))/SUM(sales)*100.0>20.0;
--2.City and Product Combinations with Profit Margin Under 20%
SELECT 
     city,
	 product,
	 SUM(sales) AS total_sales
FROM company_sales
WHERE status='Completed'
GROUP BY city,product
HAVING (SUM(sales)-SUM(cost))/SUM(sales)*100.0<20.0;
--3.Monthly Total Revenue Trend 
SELECT 
     TO_CHAR(order_date,'YYYY-MM'),
	 SUM(sales) AS total_sales
FROM company_sales
GROUP BY TO_CHAR(order_date,'YYYY-MM')
ORDER BY TO_CHAR(order_date,'YYYY-MM') ASC;
--4.Customer Share of Total Revenue
WITH percentage AS(
SELECT 
     customer,
	 SUM(sales) AS total_sales
FROM company_sales
GROUP BY customer
)
SELECT 
     customer,
	 total_sales,
     SUM(total_sales) OVER() AS general_summa,
     ROUND(total_sales/(SUM(total_sales) OVER())*100.0,3) AS revenue_share_pct
FROM percentage;
--5.Repeat Customers and Their Total Revenue
SELECT 
     customer,
	 SUM(sales) AS total_sales,
	 COUNT(order_id)
FROM company_sales
WHERE status='Completed'
GROUP BY customer
HAVING COUNT(order_id)>1
ORDER BY total_sales DESC;
--6.Top Customers by Sales Each Month
SELECT*
FROM(
SELECT 
     customer,
     TO_CHAR(order_date,'YYYY-MM') AS monthly_sales,
     SUM(sales) AS total_sales,
     RANK() OVER(PARTITION BY TO_CHAR(order_date,'YYYY-MM') ORDER BY MAX(sales)) AS  RANKING
FROM company_sales
GROUP  BY customer,TO_CHAR(order_date,'YYYY-MM'))
WHERE RANKING<=1;
---7 Best-Selling Product by Total Sales
SELECT 
     product,
	 SUM(sales) AS total_sales,
	 COUNT(*)
FROM company_sales
WHERE status='Completed'
GROUP BY product
ORDER BY total_sales DESC
LIMIT 1;
--8 Most Profitable Customer
SELECT 
     customer,
	 SUM(sales-cost) AS total_profit
FROM company_sales
GROUP BY customer
ORDER BY total_profit DESC
LIMIT 1;
--9 Days Between First and Last Order
SELECT 
     MAX(order_date),
     MIN(order_date),
     MAX(order_date)-MIN(order_date) AS days_between_first_and_last_order
FROM company_sales;
--10 Top 5 Products in the Last 12 Months (1 Year)
WITH top_five AS(
SELECT 
     product,
	 SUM(sales) AS total_sales
FROM company_sales
WHERE order_date>=CURRENT_DATE-INTERVAL '12 Months' AND status='Completed'
GROUP BY product
ORDER BY total_sales DESC
)
SELECT 
     product,
	 total_sales,
     RANK() OVER(ORDER BY total_sales DESC)
FROM top_five
LIMIT 5;
--11 Customer Order Count in the Last 8 Months
WITH customers_satislar AS(
SELECT 
     customer,
     order_date,
     COUNT(order_id) AS daily_orders
FROM company_sales
GROUP BY customer,order_date
)
SELECT 
    customer,
    order_date,
    daily_orders,
	SUM(daily_orders) OVER(PARTITION BY customer) AS total_orders
FROM customers_satislar
WHERE order_date>=CURRENT_DATE-INTERVAL '8 Months'
ORDER BY order_date;
--12 Monthly Profit and Month-Over-Month Change
WITH monthly_change AS(
SELECT 
     TO_CHAR(order_date,'YYYY/MM') AS monthly,
	 SUM(sales)-SUM(cost) AS PROFIT
FROM company_sales
GROUP BY TO_CHAR(order_date,'YYYY/MM')
)
SELECT 
      monthly,
	  PROFIT,
      NULLIF(LAG(PROFIT) OVER(ORDER BY monthly ASC),0) AS previous_month,
      PROFIT-NULLIF(LAG(PROFIT) OVER(ORDER BY monthly ASC),0) AS change,
      ROUND(
           ((PROFIT-LAG(PROFIT) OVER(ORDER BY monthly ASC))/NULLIF(LAG(PROFIT) OVER (ORDER BY monthly ASC),0))*100.0,2) AS change_pct
FROM monthly_change
ORDER BY monthly;
--13 First Order Late,Last Order Date and Order Count per Customer 
WITH everything_for_customers AS(
SELECT 
     customer,
	 TO_CHAR(order_date,'MM-DD') AS DATE_WITH
FROM company_sales
GROUP BY customer,TO_CHAR(order_date,'MM-DD')
),
second_table AS (
SELECT customer,
       RANK() OVER(PARTITION BY customer ORDER BY DATE_WITH DESC) AS RNK,
       MAX(DATE_WITH) OVER(PARTITION BY customer),
       MIN(DATE_WITH) OVER(PARTITION BY customer),
       COUNT(*) OVER(PARTITION BY customer)
FROM everything_for_customers)
SELECT *
FROM second_table
WHERE RNK<=1;












