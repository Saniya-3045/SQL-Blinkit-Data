create database blinkit 
use blinkit

select * from [dbo].[BlinkIT Grocery Data]

select count(*) from [dbo].[BlinkIT Grocery Data]

--Data Cleaning

update [dbo].[BlinkIT Grocery Data]
set [Item_Fat_Content] = 
case 
when [Item_Fat_Content] in ('LF' , 'low fat') then 'Low Fat'
when [Item_Fat_Content] = 'reg' then 'Regular'
else [Item_Fat_Content] 
end 

-- Query To Check Data has been cleaned or not
select distinct [Item_Fat_Content] from [dbo].[BlinkIT Grocery Data]

-- KPI'S
-- 1.Total Sales: The overall revenue generated from all items sold
select cast(sum(Total_Sales)/1000000 as decimal(10,2)) as Total_Sales_Millions
from [dbo].[BlinkIT Grocery Data]

select cast(sum(Total_Sales)/1000000 as decimal(10,2)) as Total_Sales_Millions
from [dbo].[BlinkIT Grocery Data] 
where [Outlet_Establishment_Year]=2022

-- 2.Average Sales: The average revenue per sale.
select cast(avg(Total_Sales) as decimal(10,0)) as Avg_sales
from [dbo].[BlinkIT Grocery Data] 
where [Outlet_Establishment_Year]=2022

-- 3.Number of Items: The total count of different items sold.
select count(*) as No_of_items
from [dbo].[BlinkIT Grocery Data] 
where [Outlet_Establishment_Year]=2022

-- 4.Average Rating: The average customer rating for items sold. 
select cast(avg(Rating) as decimal(10,2)) as Avg_Rating
from [dbo].[BlinkIT Grocery Data] 

select * from [dbo].[BlinkIT Grocery Data]

-- 1.Total Sales by Fat Content:
	/* 
	Objective: Analyze the impact of fat content on total sales.
	Additional KPI Metrics: Assess how other KPIs (Average Sales, Number of Items, Average Rating) vary with fat content.
    */
select Item_Fat_Content , 
cast(sum([Total_Sales])/1000 as decimal(10,2)) as Sales_Thousands,
cast(avg([Total_Sales]) as decimal(10,1)) as Avg_sales,
count(*) as No_of_items,
cast(avg(Rating) as decimal(10,2)) as Avg_rating
from [dbo].[BlinkIT Grocery Data]
group by Item_Fat_Content

-- 2. Total Sales by Item Type:
	/*
	Objective: Identify the performance of different item types in terms of total sales.
	Additional KPI Metrics: Assess how other KPIs (Average Sales, Number of Items, Average Rating) vary with fat content.
    */

select Item_Type, 
cast(sum(Total_Sales)/1000 as decimal(10,2)) as Sales_Thousands,
cast(avg(Total_Sales) as decimal(10,1))as Avg_Sales,
count(*) as No_of_items,
cast(avg(Rating) as decimal(10,2)) as Avg_rating
from [dbo].[BlinkIT Grocery Data]
group by Item_Type

-- 3.Fat Content by Outlet for Total Sales:
    /*
	Objective: Compare total sales across different outlets segmented by fat content.
	Additional KPI Metrics: Assess how other KPIs (Average Sales, Number of Items, Average Rating) vary with fat content.
    */

select [Outlet_Location_Type],[Item_Fat_Content],
cast(sum(Total_sales) as decimal(10,2)) as Tot_sales 
from [dbo].[BlinkIT Grocery Data]
group by [Outlet_Location_Type],[Item_Fat_Content]

--or 

select [Outlet_Location_Type],
	isnull([Low Fat],0) as Low_Fat,
	isnull([Regular],0) as Regular
from 
(select  [Outlet_Location_Type],[Item_Fat_Content],
cast(sum(Total_sales) as decimal(10,2)) as Tot_sales
from [dbo].[BlinkIT Grocery Data]
group by [Outlet_Location_Type],[Item_Fat_Content]
)as source_table
pivot 
(
sum(Tot_sales) 
for Item_Fat_Content in ([Low Fat],[Regular])
)
as PivotTable
order by Outlet_Location_Type

 -- 4.Total Sales by Outlet Establishment:
	/*
	Objective: Evaluate how the age or type of outlet establishment influences total sales.
	*/

select Outlet_Establishment_Year ,
cast(sum(Total_Sales) as decimal(10,2)) as Tot_Sales,
cast(avg(Total_Sales) as decimal(10,1)) as Avg_Sales,
count(*) as No_of_items,
cast(avg(Rating) as decimal(10,2))as Avg_Rating
from [dbo].[BlinkIT Grocery Data]
group by Outlet_Establishment_Year
order by Outlet_Establishment_Year

-- CHART'S REQUIREMENT
-- 1.Percentage of Sales by Outlet Size:
	/*
	Objective: Analyze the correlation between outlet size and total sales.
	*/
select Outlet_Size , 
cast(sum(Total_Sales) as decimal(10,2)) as Tot_sales
from [dbo].[BlinkIT Grocery Data]
group by Outlet_Size 

select Outlet_Size,
cast(sum(Total_Sales) as decimal(10,2)) as Tot_Sales,
cast((sum(Total_Sales) *100.0 / sum(sum(Total_Sales)) over())
as decimal(10,2)) as Sales_Percentage
from [dbo].[BlinkIT Grocery Data]
group by Outlet_Size 
order by Tot_Sales desc 

-- 2.Sales by Outlet Location:
	/*
	Objective: Assess the geographic distribution of sales across different locations.
	*/
select Outlet_Location_Type, 
cast(sum(Total_Sales) as decimal(10,2)) as Tot_Sales,
cast((sum(Total_Sales) *100.0 /sum(sum(Total_Sales))over())as decimal(10,2))
as Sales_Percentage,
cast(avg(Total_Sales) as decimal(10,1)) as Avg_Sales,
count(*) as No_of_items , 
cast(avg(Rating) as decimal(10,2)) as Avg_Rating 
from [dbo].[BlinkIT Grocery Data]
group by Outlet_Location_Type
order by Tot_Sales desc

-- 3.All Metrics by Outlet Type:
	/*
	Objective: Provide a comprehensive view of all key metrics (Total Sales, Average Sales, Number of 	Items, Average Rating) broken down by different outlet types.
	*/

select Outlet_Type,
cast(sum(Total_Sales) as decimal(10,2)) as Tot_Sales,
cast(avg(Total_Sales) as decimal(10,0)) as Avg_sales,
count(*) as no_of_items,
cast(avg(Rating) as decimal(10,2)) as Avg_rating,
cast(avg(Item_Visibility) as decimal(10,2)) as Item_Visibility
from  [dbo].[BlinkIT Grocery Data]
group by Outlet_Type 
order by Tot_Sales desc