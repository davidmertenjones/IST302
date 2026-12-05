--Skip ahead to Line 96 for table creation/data migration
--View begin on Line 524
SELECT DISTINCT CUST_MARITAL_STATUS
FROM LIY26.dbo.LI_CUSTOMERS_EXT

SELECT DISTINCT CUST_INCOME_LEVEL
FROM LIY26.dbo.LI_CUSTOMERS_EXT

--SELECT COUNT(*)
SELECT *
FROM LIY26.dbo.LI_CUSTOMERS_EXT

--SELECT COUNT(*)
SELECT *
FROM LIY26.dbo.LI_CUSTOMERS_INTX

--SELECT COUNT(*)
SELECT *
FROM LIY26.dbo.LI_CHANNELS

--SELECT COUNT(*)
SELECT *
FROM LIY26.dbo.LI_PRODUCTS

--SELECT COUNT(*)
SELECT *
FROM LIY26.dbo.LI_PROMOTIONS
WHERE PROMO_BEGIN_DATE > PROMO_END_DATE

--SELECT COUNT(*)
SELECT *
FROM LIY26.dbo.LI_SALES_12_13

--SELECT COUNT(*)
SELECT *
FROM LIY26.dbo.LI_SALES_14

--Check Unit Price of Product #45 for correlation with other variables
--No correlation found
SELECT *
FROM LIY26.dbo.LI_SALES_14 as s14
JOIN LIY26.dbo.LI_CUSTOMERS_EXT as ext
ON s14.CUST_ID = ext.CUST_ID
JOIN LIY26.dbo.LI_CUSTOMERS_INTX as intx
ON ext.CUST_ID = intx.CUST_ID
WHERE PROD_ID = 45
ORDER BY s14.PAYMENT_DATE, s14.UNIT_PRICE

SELECT DISTINCT s14.PROMO_ID
FROM LIY26.dbo.LI_SALES_14 as s14
JOIN LIY26.dbo.LI_CUSTOMERS_EXT as ext
ON s14.CUST_ID = ext.CUST_ID
JOIN LIY26.dbo.LI_CUSTOMERS_INTX as intx
ON ext.CUST_ID = intx.CUST_ID
WHERE PROD_ID = 45

SELECT *
FROM LIY26.dbo.LI_PROMOTIONS


SELECT DISTINCT CUST_TOTAL
FROM LIY26.dbo.LI_CUSTOMERS_INTX

SELECT DISTINCT COUNTRY_ID
FROM LIY26.dbo.LI_CUSTOMERS_INTX

SELECT *
FROM LIY26.dbo.LI_PRODUCTS
WHERE PROD_ID = 45

SELECT *
FROM LIY26.dbo.LI_PRODUCTS
WHERE PROD_LIST_PRICE != PROD_MIN_PRICE

SELECT *
FROM LIY26.dbo.LI_PRODUCTS
WHERE PROD_SUBCATEGORY != PROD_SUBCAT_DESC

SELECT *
FROM LIY26.dbo.LI_PRODUCTS
WHERE PROD_CATEGORY != PROD_CAT_DESC

SELECT *
FROM LIY26.dbo.LI_PRODUCTS
WHERE PROD_CATEGORY = 'ELECTRONICS'

SELECT *
FROM LIY26.dbo.LI_PRODUCTS
WHERE PROD_WEIGHT_CLASS = 4
/*
Only one product (Bounce, PROD_ID: 139) has a weight class other than 1
*/

SELECT DISTINCT(PROD_UNIT_OF_MEASURE)
FROM LIY26.dbo.LI_PRODUCTS

SELECT DISTINCT(PROD_PACK_SIZE)
FROM LIY26.dbo.LI_PRODUCTS

--CREATE NEW TABLES, MIGRATE DATA FROM OLD TABLES
--Country

DROP TABLE IF EXISTS country_new

CREATE TABLE country_new (
    COUNTRY_ID INT PRIMARY KEY NOT NULL,
    COUNTRY_NAME VARCHAR(50) NOT NULL,
    COUNTRY_SUBREGION VARCHAR(50) NOT NULL CHECK (
        COUNTRY_SUBREGION IN (
            'East Asia',
            'West Africa',
            'North Asia',
            'Southern America',
            'SouthWestern Europe',
            'NorthWestern Europe',
            'South Asia',
            'Southern Africa',
            'Northern America',
            'Australia'
            )
        ),
    COUNTRY_REGION VARCHAR(50) NOT NULL CHECK (
        COUNTRY_REGION IN(
            'Oceania',
            'Europe',
            'Americas',
            'Africa',
            'Asia'
        )
    )
)

INSERT INTO country_new (
    COUNTRY_ID,
    COUNTRY_NAME,
    COUNTRY_SUBREGION,
    COUNTRY_REGION
)

SELECT
    COUNTRY_ID,
    COUNTRY_NAME,
    COUNTRY_SUBREGION,
    COUNTRY_REGION
 
FROM LIY26.dbo.LI_CUSTOMERS_INTX
GROUP BY COUNTRY_ID, COUNTRY_NAME, COUNTRY_REGION, COUNTRY_SUBREGION

SELECT * FROM country_new

--Product

-- Keep PROD_SUBCAT_DESC, drop PROD_SUBCATEGORY
-- Keep PROD_CAT_DESC, drop PROD_CATEGORY
-- Keep PROD_LIST_PRICE, drop PROD_MIN_PRICE

DROP TABLE IF EXISTS products_new

CREATE TABLE products_new (
    PROD_ID INT PRIMARY KEY NOT NULL,
    PROD_DESC VARCHAR(100) NOT NULL,
    PROD_LIST_PRICE MONEY NOT NULL CHECK(PROD_LIST_PRICE > 0),
    PROD_CATEGORY VARCHAR(100) NOT NULL CHECK(PROD_CATEGORY IN (
        'Electronics', 'Hardware', 'Peripherals and Accessories', 'Photo', 'Software/Other')
    ),
    PROD_SUBCAT_DESC VARCHAR(100) NOT NULL CHECK(PROD_SUBCAT_DESC IN (
        'Accessories', 'Bulk Pack Diskettes', 'Camcorders', 'Camera Batteries',
        'Camera Media', 'Cameras', 'CD-ROM', 'Desktop PCs', 'Documentation',
        'Game Consoles', 'Home Audio', 'Memory', 'Modems/Fax', 'Monitors',
        'Operating Systems', 'Portable PCs', 'Printer Supplies', 'Recordable CDs',
        'Recordable DVD Discs', 'Y Box Accessories', 'Y Box Games')
    ),
    PROD_WEIGHT_CLASS INT NOT NULL CHECK (PROD_WEIGHT_CLASS IN(1, 2, 3, 4)),
    PROD_UNIT_OF_MEASURE VARCHAR(1) NOT NULL,
    PROD_PACK_SIZE VARCHAR(1) NOT NULL
    )

INSERT INTO products_new (
    PROD_ID,
    PROD_DESC,
    PROD_LIST_PRICE,
    PROD_CATEGORY,
    PROD_SUBCAT_DESC,  
    PROD_WEIGHT_CLASS,
    PROD_UNIT_OF_MEASURE,
    PROD_PACK_SIZE 
)

SELECT
    PROD_ID,
    PROD_DESC,
    PROD_LIST_PRICE,
    PROD_CAT_DESC,
    PROD_SUBCAT_DESC,
    PROD_WEIGHT_CLASS,
    PROD_UNIT_OF_MEASURE,
    PROD_PACK_SIZE

FROM LIY26.dbo.LI_PRODUCTS

SELECT * FROM products_new

--Customer

DROP TABLE IF EXISTS cust_new

CREATE TABLE cust_new (
    CUST_ID INT PRIMARY KEY NOT NULL,
    CUST_FIRST_NAME VARCHAR(50) NOT NULL,
    CUST_LAST_NAME VARCHAR(50) NOT NULL,
    CUST_GENDER VARCHAR(1) NOT NULL CHECK (CUST_GENDER IN ('M', 'F')),
    CUST_YEAR_OF_BIRTH INT NOT NULL CHECK (CUST_YEAR_OF_BIRTH >= 1900 AND CUST_YEAR_OF_BIRTH <= 2026),
    CUST_MARITAL_STATUS VARCHAR(15) CHECK (
        CUST_MARITAL_STATUS IN (
            'Single',
            'Married',
            'Divorced',
            'Separated',
            'Widowed',
            '') 
        ),
    CUST_INCOME_LEVEL VARCHAR(1) CHECK(CUST_INCOME_LEVEL IN ('A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L') OR CUST_INCOME_LEVEL IS NULL),
    CUST_CREDIT_LIMIT INT NOT NULL CHECK (CUST_CREDIT_LIMIT > 0),
    CUST_MAIN_PHONE_NUMBER VARCHAR(50) NOT NULL,
    CUST_EMAIL VARCHAR(50) NOT NULL,
    CUST_STREET_ADDRESS VARCHAR(50) NOT NULL,
    CUST_POSTAL_CODE INT NOT NULL,
    CUST_CITY VARCHAR(50) NOT NULL,
    CUST_STATE_PROVINCE VARCHAR(50) NOT NULL,
    COUNTRY_ID INT FOREIGN KEY REFERENCES country_new NOT NULL
)

INSERT INTO cust_new (
    CUST_ID,
    CUST_FIRST_NAME,
    CUST_LAST_NAME,
    CUST_GENDER,
    CUST_YEAR_OF_BIRTH,
    CUST_MARITAL_STATUS,
    CUST_INCOME_LEVEL,
    CUST_CREDIT_LIMIT,
    CUST_MAIN_PHONE_NUMBER,
    CUST_EMAIL,
    CUST_STREET_ADDRESS,
    CUST_POSTAL_CODE,
    CUST_CITY,
    CUST_STATE_PROVINCE,
    COUNTRY_ID
)
    
SELECT 
    ext.CUST_ID,
    intx.CUST_FIRST_NAME,
    intx.CUST_LAST_NAME,
    ext.CUST_GENDER,
    ext.CUST_YEAR_OF_BIRTH,
    CASE
        WHEN ext.CUST_MARITAL_STATUS = 'Mar-AF' THEN 'Married'
        WHEN ext.CUST_MARITAL_STATUS = 'married' THEN 'Married'
        WHEN ext.CUST_MARITAL_STATUS = 'widow' THEN 'Widowed'
        WHEN ext.CUST_MARITAL_STATUS = 'Widowed' THEN 'Widowed'
        WHEN ext.CUST_MARITAL_STATUS = 'Divorc.' THEN 'Divorced'
        WHEN ext.CUST_MARITAL_STATUS = 'divorced' THEN 'Divorced'
        WHEN ext.CUST_MARITAL_STATUS = 'Separ.' THEN 'Separated'
        WHEN ext.CUST_MARITAL_STATUS = 'NeverM' THEN 'Single'
        WHEN ext.CUST_MARITAL_STATUS = 'single' THEN 'Single'
        WHEN ext.CUST_MARITAL_STATUS = 'Mabsent' THEN NULL
        WHEN ext.CUST_MARITAL_STATUS = '' THEN NULL
        ELSE ext.CUST_MARITAL_STATUS
    END AS CUST_MARITAL_STATUS,
    CASE 
        WHEN ext.CUST_INCOME_LEVEL = '“A: Below 30,000“' THEN 'A'
        WHEN ext.CUST_INCOME_LEVEL = '“B: 30,000 - 49,999“' THEN 'B'
        WHEN ext.CUST_INCOME_LEVEL = '“C: 50,000 - 69,999“' THEN 'C'
        WHEN ext.CUST_INCOME_LEVEL = '“D: 70,000 - 89,999“' THEN 'D'
        WHEN ext.CUST_INCOME_LEVEL = '“E: 90,000 - 109,999“' THEN 'E'
        WHEN ext.CUST_INCOME_LEVEL = '“F: 110,000 - 129,999“' THEN 'F'
        WHEN ext.CUST_INCOME_LEVEL = '“G: 130,000 - 149,999“' THEN 'G'
        WHEN ext.CUST_INCOME_LEVEL = '“H: 150,000 - 169,999“' THEN 'H'
        WHEN ext.CUST_INCOME_LEVEL = '“I: 170,000 - 189,999“' THEN 'I'
        WHEN ext.CUST_INCOME_LEVEL = '“J: 190,000 - 249,999“' THEN 'J'
        WHEN ext.CUST_INCOME_LEVEL = '“K: 250,000 - 299,999“' THEN 'K'
        WHEN ext.CUST_INCOME_LEVEL = '“L: 300,000 and above“' THEN 'L'
        WHEN ext.CUST_INCOME_LEVEL = '' THEN NULL
    END AS CUST_INCOME_LEVEL,
    ext.CUST_CREDIT_LIMIT,
    intx.CUST_MAIN_PHONE_NUMBER,
    intx.CUST_EMAIL,
    intx.CUST_STREET_ADDRESS,
    intx.CUST_POSTAL_CODE,
    intx.CUST_CITY,
    intx.CUST_STATE_PROVINCE,
    intx.COUNTRY_ID
FROM LIY26.dbo.LI_CUSTOMERS_INTX as intx
JOIN LIY26.dbo.LI_CUSTOMERS_EXT as ext
ON intx.CUST_ID = ext.CUST_ID



SELECT DISTINCT CUST_MARITAL_STATUS
FROM cust_new

SELECT DISTINCT CUST_INCOME_LEVEL
FROM cust_new


SELECT DISTINCT PROMO_CATEGORY FROM LIY26.dbo.LI_PROMOTIONS

--Promotion

DROP TABLE IF EXISTS promo_new

CREATE TABLE promo_new (
    PROMO_ID INT PRIMARY KEY NOT NULL,
    PROMO_NAME VARCHAR(50) NOT NULL,
    PROMO_SUBCATEGORY VARCHAR(50) NOT NULL CHECK(
        PROMO_SUBCATEGORY IN(
            'ad', 'ad magazine', 'ad news', 'billboard', 'coupon magazine',
            'coupon news', 'downtown billboard', 'freeway billboard',
            'general flyer', 'hospital flyer', 'household flyer',
            'loyal customer discount', 'manufacture rebate magazine',
            'manufacture rebate news', 'newspaper', 'NO PROMOTION',
            'online discount', 'promotion movie', 'radio commercial',
            'radio program sponsorship', 'TV commercial', 'TV program sponsorship'
        )
    ),
    PROMO_CATEGORY VARCHAR(50) NOT NULL CHECK(
        PROMO_CATEGORY IN (
            'ad news', 'flyer', 'internet', 'magazine', 'newspaper',
            'NO PROMOTION', 'post', 'radio', 'TV'
        )
    ),
    PROMO_COST INT NOT NULL CHECK (PROMO_COST >= 0),
    PROMO_BEGIN_DATE DATE NOT NULL,
    PROMO_END_DATE DATE NOT NULL, 

    CONSTRAINT promo_dates CHECK(PROMO_END_DATE >= PROMO_BEGIN_DATE)
)

INSERT INTO promo_new (
    PROMO_ID,
    PROMO_NAME,
    PROMO_SUBCATEGORY,
    PROMO_CATEGORY,
    PROMO_COST,
    PROMO_BEGIN_DATE,
    PROMO_END_DATE
)

SELECT
    PROMO_ID,
    PROMO_NAME,
    REPLACE(PROMO_SUBCATEGORY, 'NO RPOMOTION', 'NO PROMOTION'),
    PROMO_CATEGORY,
    PROMO_COST,
    PROMO_BEGIN_DATE,
    PROMO_END_DATE
FROM LIY26.dbo.LI_PROMOTIONS


--Channel

DROP TABLE IF EXISTS channels_new

CREATE TABLE channels_new (
    CHANNEL_ID INT PRIMARY KEY NOT NULL,
    CHANNEL_DESC VARCHAR(15) NOT NULL CHECK (
        CHANNEL_DESC IN(
            'Catalog', 'Direct Sales', 'Internet', 'Partners', 'Tele Sales'
        )
    ),
    CHANNEL_CLASS VARCHAR(15) NOT NULL CHECK (
        CHANNEL_CLASS IN(
            'Direct', 'Indirect', 'Others'
        )
    )
)

INSERT INTO channels_new (
    CHANNEL_ID,
    CHANNEL_DESC,
    CHANNEL_CLASS
)

SELECT 
    CHANNEL_ID,
    CHANNEL_DESC,
    CHANNEL_CLASS
FROM LIY26.dbo.LI_CHANNELS



SELECT * FROM country_new
SELECT * FROM products_new
SELECT * FROM cust_new
SELECT * FROM promo_new
SELECT * FROM channels_new

--Sales

DROP TABLE IF EXISTS sales_new

CREATE TABLE sales_new (
    SALESTRANS_ID INT PRIMARY KEY NOT NULL,
    SALE_DATE DATE NOT NULL,
    SHIPPING_DATE DATE,
    PAYMENT_DATE DATE,
    QUANTITY_SOLD INT NOT NULL CHECK(QUANTITY_SOLD >= 0),
    UNIT_PRICE MONEY NOT NULL CHECK(UNIT_PRICE >= 0),
    CUST_ID INT FOREIGN KEY REFERENCES cust_new NOT NULL,
    PROD_ID INT FOREIGN KEY REFERENCES products_new NOT NULL,
    CHANNEL_ID INT FOREIGN KEY REFERENCES channels_new NOT NULL,
    PROMO_ID INT FOREIGN KEY REFERENCES promo_new NOT NULL,

    CONSTRAINT pay_sale_date CHECK(PAYMENT_DATE >= SALE_DATE OR PAYMENT_DATE IS NULL),
    CONSTRAINT ship_sale_date CHECK(SHIPPING_DATE >= SALE_DATE OR SHIPPING_DATE IS NULL)
)

INSERT INTO sales_new (
    SALESTRANS_ID,
    SALE_DATE,
    SHIPPING_DATE,
    PAYMENT_DATE,
    QUANTITY_SOLD,
    UNIT_PRICE,
    CUST_ID,
    PROD_ID,
    CHANNEL_ID,
    PROMO_ID 
)

SELECT
    SALESTRANS_ID,
    SALE_DATE,
    SHIPPING_DATE,
    PAYMENT_DATE,
    QUANTITY_SOLD,
    UNIT_PRICE,
    CUST_ID,
    PROD_ID,
    CHANNEL_ID,
    PROMO_ID
FROM LIY26.dbo.LI_SALES_12_13

INSERT INTO sales_new (
    SALESTRANS_ID,
    SALE_DATE,
    SHIPPING_DATE,
    PAYMENT_DATE,
    QUANTITY_SOLD,
    UNIT_PRICE,
    CUST_ID,
    PROD_ID,
    CHANNEL_ID,
    PROMO_ID 
)

SELECT
    SALESTRANS_ID,
    SALE_DATE,
    SHIPPING_DATE,
    PAYMENT_DATE,
    QUANTITY_SOLD,
    UNIT_PRICE,
    CUST_ID,
    PROD_ID,
    CHANNEL_ID,
    PROMO_ID
FROM LIY26.dbo.LI_SALES_14

SELECT * FROM sales_new

--TBD: Add Constraint to check UNIT_PRICE equal to LIST_PRICE *OR* SALE_DATE <= Max in the existing data

SELECT MAX(SALE_DATE)
FROM sales_new

/*

--Not sure how to do this yet... may need some sort of GROUP_BY statement and a correlated query for products_new?
CREATE TRIGGER new_sales

*/

DROP TABLE IF EXISTS sales_new
DROP TABLE IF EXISTS cust_new
DROP TABLE IF EXISTS country_new
DROP TABLE IF EXISTS channels_new
DROP TABLE IF EXISTS promo_new
DROP TABLE IF EXISTS products_new


-- Existing Table Constraints

SELECT CONSTRAINT_NAME, CONSTRAINT_TYPE
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
WHERE TABLE_NAME='country_new'

SELECT CONSTRAINT_NAME, CONSTRAINT_TYPE
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
WHERE TABLE_NAME='product_new'

SELECT CONSTRAINT_NAME, CONSTRAINT_TYPE
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
WHERE TABLE_NAME='cust_new'

SELECT CONSTRAINT_NAME, CONSTRAINT_TYPE
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
WHERE TABLE_NAME='promo_new'

SELECT CONSTRAINT_NAME, CONSTRAINT_TYPE
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
WHERE TABLE_NAME='channels_new'

SELECT CONSTRAINT_NAME, CONSTRAINT_TYPE
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
WHERE TABLE_NAME='sales_new'
GO;

--When the insert operation was performed for LI_SALES_14 into sales_new, it took ~90 seconds.
--SELECT @@LOCK_TIMEOUT AS lock_timeout_ms
--SET LOCK_TIMEOUT 5000

-- Table Views
-- BV01

CREATE VIEW BV01 --Create a view for Sales Manager
AS 
	SELECT DISTINCT cust.CUST_FIRST_NAME + ' ' + cust.CUST_LAST_NAME as FULLNAME
	FROM sales_new as sales
    JOIN cust_new as cust
    ON cust.CUST_ID = sales.CUST_ID
    WHERE cust.CUST_ID in (
        SELECT sales.CUST_ID
        FROM sales_new as sales
        JOIN cust_new as cust
        ON cust.CUST_ID = sales.CUST_ID
        WHERE sales.CHANNEL_ID = 2
        )
        AND
        cust.CUST_ID in (
        SELECT sales.CUST_ID
        FROM sales_new as sales
        JOIN cust_new as cust
        ON cust.CUST_ID = sales.CUST_ID
        WHERE sales.CHANNEL_ID = 3)
        AND
        sales.SALE_DATE >= '2014-01-01'
        AND
        sales.SALE_DATE < '2015-01-01' 
    
WITH CHECK OPTION;

SELECT * FROM BV01;

-- BV02

CREATE VIEW BV02 AS
SELECT TOP 100 PERCENT
    country.COUNTRY_NAME,
    country.COUNTRY_REGION,
    prod.PROD_CATEGORY,
    SUM(sales.UNIT_PRICE * sales.QUANTITY_SOLD) as TOTAL_SALES,
    COUNT(*) as NUM_TRANSACTIONS

FROM sales_new as sales
JOIN cust_new as cust
ON cust.CUST_ID = sales.CUST_ID
JOIN country_new as country
ON cust.COUNTRY_ID = country.COUNTRY_ID
JOIN products_new as prod
ON sales.PROD_ID = prod.PROD_ID
GROUP BY country.COUNTRY_NAME, country.COUNTRY_REGION, prod.PROD_CATEGORY
ORDER BY country.COUNTRY_REGION, country.COUNTRY_NAME, prod.PROD_CATEGORY 
WITH CHECK OPTION;

SELECT * FROM BV02;

--BV03

CREATE VIEW BV03 AS
SELECT cust.CUST_FIRST_NAME + ' ' + cust.CUST_LAST_NAME as FULLNAME, sales.SALESTRANS_ID, DATEDIFF(day, SALE_DATE, PAYMENT_DATE) AS PAYMENT_DAYS_LATE
FROM sales_new as sales
JOIN cust_new as cust
ON cust.CUST_ID = sales.CUST_ID
WHERE DATEDIFF(day, SALE_DATE, PAYMENT_DATE) >= 7
WITH CHECK OPTION;

SELECT * FROM BV03;

--BV05
CREATE VIEW BV05 AS
SELECT promo.PROMO_ID, promo.PROMO_NAME, COUNT(*) AS TRANSACTIONS
FROM sales_new as sales
RIGHT JOIN promo_new as promo
ON promo.PROMO_ID = sales.PROMO_ID
GROUP BY promo.PROMO_ID, promo.PROMO_NAME
WITH CHECK OPTION;


SELECT COUNT(*)
FROM sales_new

SELECT SUM(TRANSACTIONS)
FROM BV05

--BV06



--BV07



--BV08



--BV09



--BV10



--BV11



--BV12



--BV13



--BV14



--BV15



--BV16



--Users
--Sales Manager
CREATE USER U01 WITHOUT LOGIN

--Accountant / Finance Manager
CREATE USER U02 WITHOUT LOGIN

--Marketing Manager 
CREATE USER U03 WITHOUT LOGIN

--Inventory / Product Manager 
CREATE USER U04 WITHOUT LOGIN

--Executive / Senior Manager
CREATE USER U05 WITHOUT LOGIN






