
--Creating table from Zip_code excel file

CREATE TABLE raw_zip_code_population(
	zip_code VARCHAR(10),
	population INTEGER
)

SELECT *
FROM raw_zip_code_population

SELECT COUNT(zip_code) 
FROM raw_zip_code_population


--Creating table from the customer churn excel file


CREATE TABLE customer_raw_churn (
customer_id TEXT,
gender TEXT,
age TEXT,
married TEXT,
number_of_dependents TEXT,
city TEXT,
zip_code TEXT,
latitude TEXT,
longitude TEXT,
number_of_referrals TEXT,
tenure_in_months TEXT,
offer TEXT,
phone_service TEXT,
avg_monthly_long_distance_charges TEXT,
multiple_lines TEXT,
internet_service TEXT,
internet_type TEXT,
avg_monthly_gb_download TEXT,
online_security TEXT,
online_backup TEXT,
device_protection_plan TEXT,
premium_tech_support TEXT,
streaming_tv TEXT,
streaming_movies TEXT,
streaming_music TEXT,
unlimited_data TEXT,
contract TEXT,
paperless_billing TEXT,
payment_method TEXT,
monthly_charge TEXT,
total_charges TEXT,
total_refunds TEXT,
total_extra_data_charges TEXT,
total_long_distance_charges TEXT,
total_revenue TEXT,
customer_status TEXT,
churn_category TEXT,
churn_reason TEXT	
);

SELECT COUNT (*)
FROM customer_raw_churn

--Casting the columns into their right datatypes

CREATE TABLE stg_customer_churn 
AS SELECT  age:: INTEGER,
number_of_dependents :: INTEGER,
number_of_referrals :: INTEGER,
tenure_in_months ::INTEGER,
avg_monthly_gb_download:: INTEGER,
latitude ::NUMERIC,
longitude ::NUMERIC, 
avg_monthly_long_distance_charges:: NUMERIC,
monthly_charge :: NUMERIC, 
total_charges ::NUMERIC, 
total_refunds ::NUMERIC,
total_extra_data_charges ::NUMERIC,
total_long_distance_charges ::NUMERIC, 
total_revenue:: NUMERIC,
customer_id ,
gender,
customer_status ,
churn_category ,
churn_reason ,
online_security ,
online_backup ,
device_protection_plan ,
premium_tech_support ,
streaming_tv ,
streaming_movies ,
city ,
zip_code ,
offer ,
phone_service ,
streaming_music ,
unlimited_data ,
contract ,
paperless_billing ,
payment_method ,
multiple_lines ,
internet_service ,
internet_type ,
married 
FROM customer_raw_churn;


--Checking again all the column have been imported correctly


SELECT COUNT(*) FROM stg_customer_churn

--Now we are going to proceed with a data quality check here in sql
-- 1-Unique ids

SELECT COUNT(DISTINCT customer_id) AS unique_id, COUNT(*) AS total_rows
FROM stg_customer_churn;
--Here each customer as a unique id

--2- Customer Status breakdown: How many customers are in each customer_status bucket 

SELECT customer_status, COUNT(*)
FROM stg_customer_churn
GROUP BY customer_status;
--Here there are 1869 churned, 4720 stayed, and 454 joined

--3 Now how many Nulls in the churn category
SELECT churn_category, COUNT(*)
FROM stg_customer_churn
WHERE churn_category IS NULL 
GROUP BY churn_category
--Here the result is 5174 rows where churn_category is missing 

SELECT COUNT(*) - COUNT(churn_category) AS null_churn_category,
COUNT(*)-COUNT(churn_reason) AS null_churn_reason,
COUNT(*) -COUNT(avg_monthly_gb_download)AS null_avg_monthlygb,
COUNT(*)-COUNT(avg_monthly_long_distance_charges) AS null_avg_monthly_distance
FROM stg_customer_churn;
--null_churn-category: 5174, null_churn_reason: 5174,
--null_avgmothly: 1526, null_avg_distance:682

--Calcutating the overall churn rate
SELECT COUNT(customer_id) FILTER (WHERE customer_status ='Churned') AS number_of_churners,
COUNT(customer_id) AS total_number_of_customer,
ROUND(COUNT(customer_id) FILTER (WHERE customer_status ='Churned')*100.0 / 
COUNT(customer_id),2) AS Overall_churn_rate
FROM stg_customer_churn;

--Revenue lost to churn
SELECT ROUND(SUM(monthly_charge *12),2) AS annualized_revenue_per_status,
ROUND(SUM(monthly_charge), 2) AS monthly_revenue_per_status,
ROUND(SUM(total_revenue)) AS total_revenue_per_status,
customer_status
FROM stg_customer_churn
GROUP BY customer_status;

--Worst performing contract
SELECT contract,
ROUND(COUNT(customer_id) FILTER(WHERE customer_status='Churned')*100.0 
/ COUNT(customer_id),2) AS churn_rate,
ROUND(SUM(monthly_charge) FILTER (WHERE customer_status='Churned'),2) AS lost_monthly_revenue
FROM stg_customer_churn
GROUP BY contract
ORDER BY churn_rate DESC;

-- CREATING A STAR SCHEMA IN SQL
--1 Demographic table (who the customers are)
CREATE TABLE dim_customer AS 
SELECT customer_id,
	gender,
	age,
	married,
	number_of_dependents,
	number_of_referrals
FROM stg_customer_churn;

--Testing the new table creation
SELECT *
FROM dim_customer
LIMIT 20;

-- 2 Where they live ?
CREATE TABLE dim_location AS 
SELECT DISTINCT stg_customer_churn.zip_code,
	city,
	latitude,
	longitude,
	population
FROM stg_customer_churn
LEFT JOIN raw_zip_code_population
ON stg_customer_churn.zip_code = raw_zip_code_population.zip_code;

SELECT * FROM dim_location;

--3 What are their plans and add-ons? What they do buy?
CREATE TABLE dim_service_contract AS 
SELECT customer_id,
	contract,
	offer,
	payment_method,
	paperless_billing,
	phone_service,
	multiple_lines,
	internet_service,
	internet_type,
	online_security,
	online_backup,
	device_protection_plan,
	premium_tech_support,
	streaming_tv,
	streaming_movies,
	streaming_music,
	unlimited_data
FROM stg_customer_churn;

--Verifying the query returned all the rows
SELECT COUNT(*)
FROM dim_service_contract;

-- 4 fact_customer_churn
CREATE TABLE fact_customer_churn AS 
SELECT customer_id,
	zip_code,
	tenure_in_months,
	avg_monthly_long_distance_charges,
	avg_monthly_gb_download, 
	monthly_charge, 
	total_charges, 
	total_refunds, 
	total_extra_data_charges, 
	total_long_distance_charges, 
	total_revenue,
	customer_status,
	churn_category,
	churn_reason
FROM stg_customer_churn;
	
-- Verifying the information
SELECT *
FROM fact_customer_churn;