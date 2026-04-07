Create Database Olist;

Select * from Customers;

Select * from Geolocation;

Select * from Order_Items;

Select * from Order_Payments;

Select * from Order_Reviews;

Select * from Orders;

Select * from Product_Category_Name_Translation;

Select * from Products;

Select * from Sellers;
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
# TOTAL CUSTOMERS 

Select COUNT(Customer_ID) as Total_Customers from Customers;

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
# CUSTOMERS BY CITY

Select Customer_City, COUNT(*) as Total_Customers from Customers
Group By Customer_City
Order By Total_Customers DESC;

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
# CUSTOMERS BY STATE

Select Customer_State, COUNT(*) as Total_Customers from Customers
Group By Customer_State
Order By Total_Customers DESC;

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
# TOTAL ORDERS 

Select CONCAT(ROUND(COUNT(*)/1000,2), 'K') as Total_Orders from Orders;

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
# ORDERS BY STATUS

Select Order_Status, COUNT(*) as Total_Orders from Orders
Group By Order_Status;

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
# MONTHLY ORDERS TREND                          

Select YEAR(Order_Purchase_Timestamp) as Year,
       MONTH(Order_Purchase_Timestamp) as Month,
       COUNT(*) as Total_Orders from Orders
Group By Year, Month
Order By Year, Month;

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
# TOTAL REVENUE

Select CONCAT(ROUND(SUM(Price + Freight_Value)/1000000,2), " M") 
	   as Total_Revenue from Order_Items;

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
# TOP 10 MOST SOLD PRODUCTS

Select Product_ID, COUNT(*) as Total_Quantity from Order_Items
Group By Product_ID
Order By Total_Quantity DESC
Limit 10;

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
# PAYMENT METHOD USAGE

Select Payment_Type, COUNT(*) as Total_Transactions from Order_Payments
Group By Payment_Type;

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
# TOTAL PAYMENT VALUE

Select CONCAT(ROUND(SUM(Payment_Value)/1000000,2), " M") as Total_Payment from Order_Payments;

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
# AVERAGE REVIEW SCORE

Select AVG(Review_Score) as Avg_Review_Score from Order_Reviews;

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
# REVIEW SCORE DISTRIBUTION

Select Review_Score, COUNT(*) as Total_Reveiws from Order_Reviews
Group By Review_Score
Order By Review_Score DESC;

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
# SELLERS BY STATE

Select Seller_State, COUNT(*) as Total_Sellers from Sellers
Group By Seller_State;

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
# PRODUCTS BY CATEGORY

Select Product_Category_Name, COUNT(*) as Total_Products from Products
Group By product_category_name
Order By Total_Products DESC;

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
# ORDERS BY CUSTOMER STATE

Select c.Customer_State, COUNT(o.Order_ID) as Total_Orders from Orders o
JOIN Customers c ON o.Customer_ID = c.Customer_ID
Group By c.Customer_State
Order By Total_Orders DESC;

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
# REVENUE BY MONTH

Select YEAR(o.Order_Purchase_Timestamp) as Year,
       MONTH(o.Order_Purchase_Timestamp) as Month,
       ROUND(SUM(oi.Price + oi.Freight_Value),2) as Revenue from Orders o
JOIN Order_Items oi ON o.Order_ID = oi.Order_ID
Group By Year, Month
Order By Revenue DESC;

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
# AVG REVIEW SCORE BY ORDER STATUS

Select o.Order_Status, AVG(r.Review_Score) as Avg_Score from Orders o
JOIN Order_Reviews r ON o.Order_ID = r.Order_ID
Group By o.Order_Status;

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
# TOP 10 REVENUE GENERATING PRODUCTS

Select oi.Product_ID, ROUND(SUM(oi.Price),2) as Total_Revenue
from Order_Items oi JOIN Orders o 
ON oi.Order_ID = o.Order_ID
Group By oi.Product_ID
Order By Total_Revenue DESC
Limit 10;

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
# TOP SELLERS BY REVENUE

Select s.Seller_ID, CONCAT(ROUND(SUM(oi.Price)/1000,2), " K") as Seller_Revenue from Sellers s 
JOIN Order_Items oi ON s.Seller_ID = oi.Seller_ID
Group By s.Seller_ID
Order By Seller_Revenue DESC
Limit 10;

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
# Category Revenue

Select p.Product_Category_Name, CONCAT(ROUND(SUM(oi.Price)/1000,2), " K") as Total_Revenue from Products p
JOIN Order_Items oi ON p.Product_ID = oi.Product_ID
Group By p.Product_Category_Name
Order By Total_Revenue DESC;

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
# AVERAGE DELIVERY TIME

Select ROUND(AVG(DATEDIFF(Order_Delivered_Customer_Date, Order_Purchase_Timestamp)),2) as Avg_Delivery_Days
from Orders
Where Order_Delivered_Customer_Date IS NOT NULL;

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
# MONTHLY REVENUE

Create View Monthly_Revenue as
Select YEAR(o.Order_Purchase_Timestamp) as Year,
	   MONTH(o.Order_Purchase_Timestamp) as Month,
       CONCAT(ROUND(SUM(oi.Price + oi.Freight_Value)/1000,2), " K") as Revenue
from Orders o JOIN Order_Items oi ON o.Order_ID = oi.Order_ID
Group By Year, Month;

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
# GET REVENUE BY DATE RANGE

DELIMITER //

Create Procedure GetRevenueByDateRange(IN Start_Date DATE, IN End_Date DATE)
BEGIN
Select CONCAT(ROUND(SUM(oi.Price + oi.Freight_Value)/1000000,2), " M") as Total_Revenue from Orders o
JOIN Order_Items oi ON o.Order_ID = oi.Order_ID
Where Date(o.Order_Purchase_Timestamp) BETWEEN Start_Date AND End_Date;
END //

DELIMITER ;

CALL GetRevenueByDateRange('2017-01-01', '2017-12-31'); 

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
# KPI 1 : WEEKDAY vs WEEKEND (TOTAL ORDERS & REVENUE)

Select 
CASE 
When DAYOFWEEK(o.Order_Purchase_Timestamp) IN (1,7) THEN 'Weekend'
ELSE 'Weekday'
END as Day_Type,
COUNT(DISTINCT o.Order_ID) as Total_Orders,
CONCAT(ROUND(SUM(op.Payment_Value)/1000000,2), " M") as Total_Payment_Value,
ROUND(AVG(op.Payment_Value),2) as Avg_Payment_Value from Orders o
JOIN Order_Payments op ON o.Order_ID = op.Order_ID 
Group By Day_Type;       
##########################################################################################
# (PERCENTAGE CONTRIBUTION)

Select Day_Type,
       Total_Payment_Value,
       CONCAT(ROUND(Total_Payment_Value * 100 / SUM(Total_Payment_Value) OVER(), 2), " %")
       as Percentage_Contribution from
(Select
CASE
When DAYOFWEEK(o.Order_Purchase_Timestamp) IN (1,7) THEN 'Weekend'
ELSE 'Weekday'
END as Day_Type,
CONCAT(ROUND(SUM(op.Payment_Value)/1000000,2), " M") as Total_Payment_Value from Orders o 
JOIN Order_Payments op ON o.Order_ID = op.Order_ID
Group By Day_Type) t;
############################################################################################
# (PAYMENT TYPE DISTRIBUTION)

Select
CASE
WHEN DAYOFWEEK(o.Order_Purchase_Timestamp) IN (1,7) THEN 'Weekend'
ELSE 'Weekday'
END as Day_Type,
op.Payment_Type,
COUNT(*) as Total_Transactions,
CONCAT(ROUND(SUM(op.Payment_Value)/1000,2), " K") as Total_Payment from Orders o 
JOIN Order_Payments op ON o.Order_ID = op.Order_ID
Group By Day_Type, op.Payment_Type
Order By Day_Type, Total_Payment DESC;

#################################################################################
Select
CASE
When DAYOFWEEK(o.Order_Purchase_Timestamp) IN (1,7) THEN 'Weekend'
ELSE 'Weekday'
END as Day_Type,
COUNT(o.Order_ID) as Total_Orders,
CONCAT(ROUND(SUM(op.Payment_Value)/1000000,2), "M") as Revenue,
ROUND(SUM(op.Payment_Value) / COUNT(o.Order_ID)) as Avg_Order_Value 
from Orders o JOIN Order_Payments op ON o.Order_ID = op.Order_ID
Group By Day_Type;

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
# KPI 2 : ORDERS WITH REVIEW SCORE 5 & PAYMENT TYPE AS CREDIT CARD

Select COUNT(DISTINCT o.Order_ID) as Total_Orders from Orders o
JOIN Order_Reviews r ON o.Order_ID = r.Order_ID
JOIN Order_Payments p ON o.Order_ID = p.Order_ID
Where r.Review_Score = 5 AND p.Payment_Type = 'Credit_Card';

##########################################################################
Select COUNT(DISTINCT o.Order_ID) as Total_Orders,
       CONCAT(ROUND(SUM(p.Payment_Value)/1000,2), " K") as Total_Revenue,
       ROUND(AVG(p.Payment_Value),2) as Avg_Payment_Value 
from Orders o JOIN Order_Reviews r ON o.Order_ID = r.Order_ID 
			  JOIN Order_Payments p ON o.Order_ID = p.Order_ID
Where r.Review_Score = 5 AND p.Payment_Type = 'Credit_Card';

###########################################################################
# (PERCENTAGE CONTRIBUTION)

Select ROUND(COUNT(DISTINCT
CASE
When r.Review_Score = 5 AND p.Payment_Type = 'Credit_Card' THEN o.Order_ID
END) * 100 / COUNT(DISTINCT o.Order_ID), 2) as Percentage_Of_Total_Orders
from Orders o JOIN Order_Reviews r ON o.Order_ID = r.Order_ID
              JOIN Order_Payments p ON o.Order_ID = p.Order_ID;

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
# KPI 3 : AVG DELIVERY DAYS FOR PET SHOP

Select ROUND(AVG(DATEDIFF(o.Order_Delivered_Customer_Date, o.Order_Purchase_Timestamp)), 2)
       as Avg_Delivery_Days from Orders o 
       JOIN Order_Items oi ON o.Order_ID = oi.Order_ID
       JOIN Products p ON oi.Product_ID = p.Product_ID
Where p.Product_Category_Name = 'pet_shop' AND o.Order_Delivered_Customer_date IS NOT NULL;

############################################################################################

Select ROUND(AVG(Delivery_Days), 2) as Avg_Delivery_Days from
(
Select DISTINCT o.Order_ID,
       DATEDIFF(o.Order_Delivered_Customer_Date, o.Order_Purchase_Timestamp) as Delivery_Days
from Orders o JOIN Order_Items oi ON o.Order_ID = oi.Order_ID
              JOIN Products p ON oi.Product_ID = p.Product_ID
Where p.Product_Category_Name = 'pet_shop'
AND o.Order_Delivered_Customer_Date IS NOT NULL) x;

##############################################################################################

Select
CASE
When DATEDIFF(o.Order_Delivered_Customer_Date, o.Order_Purchase_Timestamp) <= 3 THEN '0-3 Days'
When DATEDIFF(o.Order_Delivered_Customer_Date, o.Order_Purchase_Timestamp) <=7 THEN '4-7 Days'
ELSE '7+ Days'
END as Delivery_Bucket,
COUNT(DISTINCT o.Order_ID) as Total_Orders from Orders o
JOIN Order_Items oi ON o.Order_ID = oi.Order_ID
JOIN Products p ON oi.Product_ID = p.Product_ID
Where p.Product_Category_Name = 'pet_shop'
AND o.Order_Delivered_Customer_Date IS NOT NULL
Group By Delivery_Bucket;

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
# KPI 4 : AVG PRICE & PAYMENT VALUE OF SAO PAULO

Select ROUND(AVG(oi.Price),2) as Avg_Product_Price,
       ROUND(AVG(op.Payment_Value),2) as Avg_Payment_Value
from Customers c JOIN Orders o ON c.Customer_ID = o.Customer_ID
				 JOIN Order_Items oi ON o.Order_ID = oi.Order_ID
                 JOIN Order_Payments op ON o.Order_ID = op.Order_ID
Where LOWER(c.Customer_City) = 'sao paulo';

#####################################################################
# (ORDER-LEVEL AGGREGATION)

Select ROUND(AVG(Order_Price),2) as Avg_Order_Price,
	   ROUND(AVG(Order_Payment),2) as Avg_Order_Payment
from (
Select o.Order_ID, SUM(oi.Price) as Order_Price,
       SUM(op.Payment_value) as Order_Payment 
from Customers c JOIN Orders o ON c.Customer_ID = o.Customer_ID
                 JOIN Order_Items oi ON o.Order_ID = oi.Order_ID
				 JOIN Order_Payments op ON o.Order_ID = op.Order_ID
Where LOWER(c.Customer_City) = 'sao paulo'
Group By o.Order_ID) x;

######################################################################
# (TOTAL ORDERS FROM SAO PAULO)

Select COUNT(DISTINCT o.Order_ID) as Total_Orders from Customers c
JOIN Orders o ON c.Customer_ID = o.Customer_ID
Where LOWER(c.Customer_City) = 'sao paulo';

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
# KPI 5 : SHIPPING DAYS vs REVIEW SCORES

Select r.Review_Score,
       ROUND(AVG(DATEDIFF(o.Order_Delivered_Customer_Date, o.Order_Purchase_Timestamp)),2) as Avg_Shipping_Days,
       COUNT(DISTINCT o.Order_ID) as Total_Orders 
from Orders o JOIN Order_Reviews r ON o.Order_ID = r.Order_ID
Where o.Order_Delivered_Customer_Date IS NOT NULL 
Group By r.Review_Score
Order By r.Review_Score;       

##################################################################################################################
# (DISTRIBUTION BUCKETS)

Select
CASE
When DATEDIFF(o.Order_Delivered_Customer_Date, o.Order_Purchase_Timestamp) <= 3 THEN '0-3 Days'
When DATEDIFF(o.Order_Delivered_Customer_Date, o.Order_Purchase_Timestamp) <= 7 THEN '4-7 Days'
When DATEDIFF(o.Order_Delivered_Customer_Date, o.Order_Purchase_Timestamp) <= 14 THEN '8-14 Days'
ELSE '15+ Days'
END as Shipping_Bucket,
r.Review_Score,
COUNT(DISTINCT o.Order_ID) as Total_Orders
from Orders o JOIN Order_Reviews r ON o.Order_ID = r.Order_ID
Where o.Order_Delivered_Customer_Date IS NOT NULL
Group By Shipping_Bucket, r.Review_Score
Order By Shipping_Bucket, r.Review_Score;
###################################################################################################
# (CORRELATION STYLE INSIGHT)

Select(ROUND(AVG(
CASE
When r.Review_Score = 5 THEN DATEDIFF(o.Order_Delivered_Customer_Date, o.Order_Purchase_Timestamp)
END), 2)) as Avg_Days_5_Star,
ROUND(AVG(
CASE
When r.Review_Score = 1 THEN DATEDIFF(o.Order_Delivered_Customer_date, o.Order_Purchase_Timestamp)
END), 2) as Avg_Days_1_Star 
from Orders o JOIN Order_Reviews r ON o.Order_ID = r.Order_ID
Where o.Order_Delivered_Customer_Date IS NOT NULL;

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------