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

SELECT DISTINCT COUNTRY_REGION FROM country_new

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
WHERE TABLE_NAME='products_new'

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

CREATE OR ALTER VIEW BV01_MultiChannel_Customers --Create a view for Sales Manager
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

SELECT * FROM BV01_MultiChannel_Customers;

-- BV02

CREATE OR ALTER VIEW BV02_Sales_By_Region_Category AS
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

SELECT * FROM BV02_Sales_By_Region_Category;

--BV03

CREATE OR ALTER VIEW BV03_Customer_Payment_Status AS
SELECT cust.CUST_FIRST_NAME + ' ' + cust.CUST_LAST_NAME as FULLNAME, sales.SALESTRANS_ID, DATEDIFF(day, SALE_DATE, PAYMENT_DATE) AS DAYS_TO_PAY
FROM sales_new as sales
JOIN cust_new as cust
ON cust.CUST_ID = sales.CUST_ID
WHERE DATEDIFF(day, SALE_DATE, PAYMENT_DATE) >= 7
WITH CHECK OPTION;

SELECT * FROM BV03_Customer_Payment_Status;

--BV04
CREATE OR ALTER VIEW BV04_Record_Payment AS
SELECT
    sales.SALESTRANS_ID,
    sales.SALE_DATE,
    sales.SHIPPING_DATE,
    sales.PAYMENT_DATE,
    sales.QUANTITY_SOLD,
    sales.UNIT_PRICE,
    sales.CUST_ID,
    sales.PROD_ID,
    sales.CHANNEL_ID,
    sales.PROMO_ID,
    DATEDIFF(day, SALE_DATE, PAYMENT_DATE) AS DAYS_TO_PAY
    
FROM sales_new as sales
GO

SELECT * FROM BV04_Record_Payment
GO

--BV05
CREATE OR ALTER VIEW BV05_Promotion_Sales AS
SELECT promo.PROMO_ID, promo.PROMO_NAME, COUNT(*) AS TRANSACTIONS
FROM sales_new as sales
RIGHT JOIN promo_new as promo
ON promo.PROMO_ID = sales.PROMO_ID
GROUP BY promo.PROMO_ID, promo.PROMO_NAME
WITH CHECK OPTION;

SELECT SUM(TRANSACTIONS)
FROM BV05_Promotion_Sales

--BV06

CREATE OR ALTER PROCEDURE BV06_Extend_Promotion
    @PromoId INT,
    @Days    INT = 14
AS
BEGIN
    SET NOCOUNT ON;

    -- days must be positive
    IF @Days <= 0
    BEGIN
        PRINT 'Days must be greater than 0.';
        RETURN;
    END

    -- promotion must exist (and not NO PROMOTION)
    IF NOT EXISTS (SELECT 1 FROM promo_new
                   WHERE PROMO_ID = @PromoId
                     AND PROMO_CATEGORY != 'NO PROMOTION')
    BEGIN
        PRINT 'Promotion not found.';
        RETURN;
    END

    UPDATE promo_new
    SET    PROMO_END_DATE = DATEADD(DAY, @Days, PROMO_END_DATE)
    WHERE  PROMO_ID = @PromoId;

    SELECT PROMO_ID, PROMO_NAME, PROMO_BEGIN_DATE, PROMO_END_DATE
    FROM   promo_new
    WHERE  PROMO_ID = @PromoId;
END;
GO

--BV07

CREATE OR ALTER VIEW BV07_Products_Stopped_Selling
AS
    -- sold in the first half of 2014
    SELECT PROD_ID
    FROM   sales_new
    WHERE  SALE_DATE BETWEEN '2014-01-01' AND '2014-06-30'

    EXCEPT

    -- sold in the second half of 2014
    SELECT PROD_ID
    FROM   sales_new
    WHERE  SALE_DATE BETWEEN '2014-07-01' AND '2014-12-31';
GO

--BV08

CREATE OR ALTER PROCEDURE BV08_Delete_Unsold_Products
AS
BEGIN
    SET NOCOUNT ON;

    -- delete products with no sales
    DELETE FROM products_new
    OUTPUT deleted.PROD_ID, deleted.PROD_DESC
    WHERE NOT EXISTS (SELECT 1 FROM sales_new
                      WHERE sales_new.PROD_ID = products_new.PROD_ID);

    PRINT CAST(@@ROWCOUNT AS VARCHAR(10)) + ' product(s) removed.';
END;
GO

--BV09

CREATE OR ALTER VIEW BV09_Monthly_Revenue_Region_Channel
WITH SCHEMABINDING
AS
    SELECT
        MONTH(s.SALE_DATE)                            AS SALE_MONTH,
        co.COUNTRY_REGION,
        ch.CHANNEL_CLASS,
        SUM(ISNULL(s.QUANTITY_SOLD * s.UNIT_PRICE, 0)) AS TOTAL_REVENUE,
        SUM(s.QUANTITY_SOLD)                          AS TOTAL_UNITS,
        COUNT_BIG(*)                                  AS TRANSACTION_COUNT
    FROM dbo.sales_new    AS s
    JOIN dbo.cust_new     AS c  ON c.CUST_ID     = s.CUST_ID
    JOIN dbo.country_new  AS co ON co.COUNTRY_ID = c.COUNTRY_ID
    JOIN dbo.channels_new AS ch ON ch.CHANNEL_ID = s.CHANNEL_ID
    WHERE YEAR(s.SALE_DATE) = 2014
    GROUP BY MONTH(s.SALE_DATE), co.COUNTRY_REGION, ch.CHANNEL_CLASS;
GO

CREATE UNIQUE CLUSTERED INDEX IX_BV09
ON BV09_Monthly_Revenue_Region_Channel (SALE_MONTH, COUNTRY_REGION, CHANNEL_CLASS);
GO

--BV10

CREATE OR ALTER VIEW BV10_HighValue_Slow_Shipments
AS
    SELECT TOP 100 PERCENT
        s.SALESTRANS_ID,
        s.SALE_DATE,
        s.SHIPPING_DATE,
        DATEDIFF(DAY, s.SALE_DATE, s.SHIPPING_DATE) AS DAYS_TO_SHIP,
        s.QUANTITY_SOLD * s.UNIT_PRICE              AS AMOUNT_SOLD,
        c.CUST_FIRST_NAME + ' ' + c.CUST_LAST_NAME  AS CUSTOMER_NAME,
        co.COUNTRY_NAME,
        p.PROD_ID,
        p.PROD_DESC
    FROM sales_new    AS s
    JOIN cust_new     AS c  ON c.CUST_ID     = s.CUST_ID
    JOIN country_new  AS co ON co.COUNTRY_ID = c.COUNTRY_ID
    JOIN products_new AS p  ON p.PROD_ID     = s.PROD_ID
    WHERE s.SALE_DATE BETWEEN '2014-01-01' AND '2014-12-31'
      AND s.QUANTITY_SOLD * s.UNIT_PRICE > 1000
      AND DATEDIFF(DAY, s.SALE_DATE, s.SHIPPING_DATE) > 2
    ORDER BY DAYS_TO_SHIP DESC, AMOUNT_SOLD DESC;

GO

SELECT * FROM BV10_HighValue_Slow_Shipments

--BV11



/* BV11 (BQ11) – Every 2014 sale with its sales channel description and class, so channel performance can be reviewed */
CREATE OR ALTER VIEW dbo.BV11_Sales_With_Channel
AS
SELECT
    s.SALESTRANS_ID,
    s.SALE_DATE,
    s.CUST_ID,
    s.PROD_ID,
    s.QUANTITY_SOLD,
    s.QUANTITY_SOLD * s.UNIT_PRICE AS AMOUNT_SOLD,
    ch.CHANNEL_ID,
    ch.CHANNEL_DESC,
    ch.CHANNEL_CLASS
FROM dbo.sales_new AS s
INNER JOIN dbo.channels_new AS ch
        ON s.CHANNEL_ID = ch.CHANNEL_ID
WHERE s.SALE_DATE >= '20140101' AND s.SALE_DATE < '20150101';
GO

/* Return the expected records: every 2014 sale with channel description and class */
SELECT
    SALESTRANS_ID,
    SALE_DATE,
    CUST_ID,
    PROD_ID,
    QUANTITY_SOLD,
    AMOUNT_SOLD,
    CHANNEL_ID,
    CHANNEL_DESC,
    CHANNEL_CLASS
FROM dbo.BV11_Sales_With_Channel
ORDER BY CHANNEL_CLASS, CHANNEL_DESC, SALE_DATE, SALESTRANS_ID;
GO

--validate BV11 created above

/* 1. Row count: view vs. base table (2014 only). Expect view_rows = base_rows_2014. Any gap is sales dropped by the INNER JOIN. */
SELECT
    (SELECT COUNT(*) FROM dbo.BV11_Sales_With_Channel) AS view_rows,
    (SELECT COUNT(*) FROM dbo.sales_new
      WHERE SALE_DATE >= '20140101' AND SALE_DATE < '20150101') AS base_rows_2014;

/* 2. Sales that were dropped (no matching channel). */
SELECT s.*
FROM dbo.sales_new AS s
LEFT JOIN dbo.channels_new AS ch ON s.CHANNEL_ID = ch.CHANNEL_ID
WHERE s.SALE_DATE >= '20140101' AND s.SALE_DATE < '20150101'
  AND ch.CHANNEL_ID IS NULL;

/* 3. Duplicate rows (channel lookup must be unique on CHANNEL_ID). */
SELECT SALESTRANS_ID, COUNT(*) AS cnt
FROM dbo.BV11_Sales_With_Channel
GROUP BY SALESTRANS_ID
HAVING COUNT(*) > 1;

SELECT CHANNEL_ID, COUNT(*) AS cnt
FROM dbo.channels_new
GROUP BY CHANNEL_ID
HAVING COUNT(*) > 1;

/* 4. Date range check. Expect min >= 2014-01-01 and max <= 2014-12-31. */
SELECT MIN(SALE_DATE) AS min_sale_date,
       MAX(SALE_DATE) AS max_sale_date
FROM dbo.BV11_Sales_With_Channel;

/* 5. Rows outside 2014 that leaked into the view */
SELECT COUNT(*) AS rows_outside_2014
FROM dbo.BV11_Sales_With_Channel
WHERE SALE_DATE < '20140101' OR SALE_DATE >= '20150101';

/* 6. Channel attributes match the lookup table */
SELECT v.SALESTRANS_ID, v.CHANNEL_ID,
       v.CHANNEL_DESC  AS view_desc,  ch.CHANNEL_DESC  AS table_desc,
       v.CHANNEL_CLASS AS view_class, ch.CHANNEL_CLASS AS table_class
FROM dbo.BV11_Sales_With_Channel AS v
JOIN dbo.channels_new AS ch ON v.CHANNEL_ID = ch.CHANNEL_ID
WHERE ISNULL(v.CHANNEL_DESC,  '') <> ISNULL(ch.CHANNEL_DESC,  '')
   OR ISNULL(v.CHANNEL_CLASS, '') <> ISNULL(ch.CHANNEL_CLASS, '');

/* 7. AMOUNT_SOLD recomputed independently from the base table */
SELECT v.SALESTRANS_ID,
       v.AMOUNT_SOLD AS view_amount,
       s.QUANTITY_SOLD * s.UNIT_PRICE AS base_amount
FROM dbo.BV11_Sales_With_Channel AS v
JOIN dbo.sales_new AS s ON v.SALESTRANS_ID = s.SALESTRANS_ID
WHERE ISNULL(v.AMOUNT_SOLD, -1) <> ISNULL(s.QUANTITY_SOLD * s.UNIT_PRICE, -1);

/* 8. Total revenue and units: view vs. base. Both rows must match. */
SELECT 'view' AS source, COUNT(*) AS txns,
       SUM(QUANTITY_SOLD) AS units, SUM(AMOUNT_SOLD) AS revenue
FROM dbo.BV11_Sales_With_Channel
UNION ALL
SELECT 'base', COUNT(*),
       SUM(QUANTITY_SOLD), SUM(QUANTITY_SOLD * UNIT_PRICE)
FROM dbo.sales_new
WHERE SALE_DATE >= '20140101' AND SALE_DATE < '20150101';

/* 9. Breakdown by channel: view vs. base (every channel's counts must match). */
SELECT ch.CHANNEL_ID, ch.CHANNEL_DESC, ch.CHANNEL_CLASS,
       COUNT(v.SALESTRANS_ID) AS view_rows,
       (SELECT COUNT(*) FROM dbo.sales_new s
         WHERE s.CHANNEL_ID = ch.CHANNEL_ID
           AND s.SALE_DATE >= '20140101' AND s.SALE_DATE < '20150101') AS base_rows
FROM dbo.channels_new AS ch
LEFT JOIN dbo.BV11_Sales_With_Channel AS v ON v.CHANNEL_ID = ch.CHANNEL_ID
GROUP BY ch.CHANNEL_ID, ch.CHANNEL_DESC, ch.CHANNEL_CLASS
ORDER BY ch.CHANNEL_ID;

/* 10. Spot check: eyeball 1000 random rows against the source. */
SELECT TOP (1000) *
FROM dbo.BV11_Sales_With_Channel
ORDER BY NEWID();


--BV12




/* BV12 (BQ12) – Every channel, with its high-value (AMOUNT_SOLD > 500) (changed to 500 from 5000 to lower threshold to return values). Q4 2014 sales if any, plus the count of those sales per channel. Channels with no such sales show NULLs and a count of 0. */
CREATE OR ALTER VIEW dbo.BV12_Channels_HighValue_Q4
AS
SELECT
    ch.CHANNEL_ID,
    ch.CHANNEL_DESC,
    ch.CHANNEL_CLASS,
    COUNT(s.SALESTRANS_ID) OVER (PARTITION BY ch.CHANNEL_ID) AS HIGH_VALUE_SALES_COUNT,
    s.SALESTRANS_ID,
    s.SALE_DATE,
    s.CUST_ID,
    s.PROD_ID,
    s.QUANTITY_SOLD,
    s.QUANTITY_SOLD * s.UNIT_PRICE AS AMOUNT_SOLD
FROM dbo.sales_new AS s
RIGHT JOIN dbo.channels_new AS ch
        ON  s.CHANNEL_ID = ch.CHANNEL_ID
        AND s.QUANTITY_SOLD * s.UNIT_PRICE > 500
        AND s.SALE_DATE >= '20141001' AND s.SALE_DATE < '20150101';
GO

/* Channels with NO high-value sales in Q4 2014 */
SELECT DISTINCT
    CHANNEL_ID,
    CHANNEL_DESC,
    CHANNEL_CLASS,
    HIGH_VALUE_SALES_COUNT          -- always 0 here
FROM dbo.BV12_Channels_HighValue_Q4
WHERE SALESTRANS_ID IS NULL
ORDER BY CHANNEL_ID;
GO

/* Count of high-value sales per channel (every channel, including 0) */
SELECT DISTINCT
    CHANNEL_ID,
    CHANNEL_DESC,
    CHANNEL_CLASS,
    HIGH_VALUE_SALES_COUNT
FROM dbo.BV12_Channels_HighValue_Q4
ORDER BY HIGH_VALUE_SALES_COUNT DESC, CHANNEL_ID;
GO

/* Channels with its matching high-value sales, if any */
SELECT
    CHANNEL_ID,
    CHANNEL_DESC,
    CHANNEL_CLASS,
    HIGH_VALUE_SALES_COUNT,
    SALESTRANS_ID,
    SALE_DATE,
    AMOUNT_SOLD
FROM dbo.BV12_Channels_HighValue_Q4
ORDER BY CHANNEL_ID, SALE_DATE, SALESTRANS_ID;
GO

--BV13



SET ANSI_NULLS ON; SET QUOTED_IDENTIFIER ON; SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON; SET ARITHABORT ON; SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
GO

/* BV13 (BQ13) – 2014 total units sold and transaction count
                 by product category and country subregion (standard view) */
CREATE OR ALTER VIEW dbo.BV13_Units_By_Category_Subregion
AS
SELECT
    p.PROD_CATEGORY      AS PROD_CATEGORY,
    co.COUNTRY_SUBREGION,
    SUM(s.QUANTITY_SOLD) AS TOTAL_UNITS_SOLD,
    COUNT(*)             AS TRANSACTION_COUNT
FROM dbo.sales_new AS s
INNER JOIN dbo.cust_new     AS c  ON s.CUST_ID    = c.CUST_ID
INNER JOIN dbo.country_new  AS co ON c.COUNTRY_ID = co.COUNTRY_ID
INNER JOIN dbo.products_new AS p  ON s.PROD_ID    = p.PROD_ID
WHERE s.SALE_DATE >= '20140101' AND s.SALE_DATE < '20150101'
GROUP BY p.PROD_CATEGORY, co.COUNTRY_SUBREGION;
GO

/* BV13 – indexed-view version (explicit CONVERT with style 112 is deterministic) */
CREATE OR ALTER VIEW dbo.BV13_Units_By_Category_Subregion_IDX
WITH SCHEMABINDING
AS
SELECT
    p.PROD_CATEGORY                 AS PROD_CATEGORY,
    co.COUNTRY_SUBREGION,
    SUM(ISNULL(s.QUANTITY_SOLD, 0)) AS TOTAL_UNITS_SOLD,
    COUNT_BIG(*)                    AS TRANSACTION_COUNT
FROM dbo.sales_new AS s
INNER JOIN dbo.cust_new     AS c  ON s.CUST_ID    = c.CUST_ID
INNER JOIN dbo.country_new  AS co ON c.COUNTRY_ID = co.COUNTRY_ID
INNER JOIN dbo.products_new AS p  ON s.PROD_ID    = p.PROD_ID
WHERE s.SALE_DATE >= CONVERT(DATETIME, '20140101', 112)
  AND s.SALE_DATE <  CONVERT(DATETIME, '20150101', 112)
GROUP BY p.PROD_CATEGORY, co.COUNTRY_SUBREGION;
GO
CREATE UNIQUE CLUSTERED INDEX UCI_BV13
ON dbo.BV13_Units_By_Category_Subregion_IDX (PROD_CATEGORY, COUNTRY_SUBREGION);
GO

/* 2014 units sold and transaction count by category and subregion */
SELECT PROD_CATEGORY, COUNTRY_SUBREGION, TOTAL_UNITS_SOLD, TRANSACTION_COUNT
FROM dbo.BV13_Units_By_Category_Subregion
ORDER BY PROD_CATEGORY, COUNTRY_SUBREGION;
GO

/* Compare results from standard and indexed views */
SELECT PROD_CATEGORY, COUNTRY_SUBREGION, TOTAL_UNITS_SOLD, TRANSACTION_COUNT
FROM dbo.BV13_Units_By_Category_Subregion
UNION ALL
SELECT PROD_CATEGORY, COUNTRY_SUBREGION, TOTAL_UNITS_SOLD, TRANSACTION_COUNT
FROM dbo.BV13_Units_By_Category_Subregion_IDX WITH (NOEXPAND)
ORDER BY PROD_CATEGORY, COUNTRY_SUBREGION;
GO

/* Verification 1: grand totals must match across all three rows for std view, indexed view, and base tables */
SELECT 'standard view' AS source, SUM(TOTAL_UNITS_SOLD) AS units, SUM(TRANSACTION_COUNT) AS txns
FROM dbo.BV13_Units_By_Category_Subregion
UNION ALL
SELECT 'indexed view', SUM(TOTAL_UNITS_SOLD), SUM(TRANSACTION_COUNT)
FROM dbo.BV13_Units_By_Category_Subregion_IDX WITH (NOEXPAND)
UNION ALL
SELECT 'base tables', SUM(s.QUANTITY_SOLD), COUNT(*)
FROM dbo.sales_new AS s
INNER JOIN dbo.cust_new     AS c  ON s.CUST_ID    = c.CUST_ID
INNER JOIN dbo.country_new  AS co ON c.COUNTRY_ID = co.COUNTRY_ID
INNER JOIN dbo.products_new AS p  ON s.PROD_ID    = p.PROD_ID
WHERE s.SALE_DATE >= '20140101' AND s.SALE_DATE < '20150101';
GO

/* Verification 2: 2014 sales lost by the joins. true false expected. */
SELECT COUNT(*) AS sales_dropped_by_joins
FROM dbo.sales_new AS s
LEFT JOIN dbo.cust_new     AS c  ON s.CUST_ID    = c.CUST_ID
LEFT JOIN dbo.country_new  AS co ON c.COUNTRY_ID = co.COUNTRY_ID
LEFT JOIN dbo.products_new AS p  ON s.PROD_ID    = p.PROD_ID
WHERE s.SALE_DATE >= '20140101' AND s.SALE_DATE < '20150101'
  AND (c.CUST_ID IS NULL OR co.COUNTRY_ID IS NULL OR p.PROD_ID IS NULL);
GO

--BV14

/* BV14 (BQ14) – 2014 largest and smallest quantity sold in a single transaction
                 by product category and country region (standard view) */
CREATE OR ALTER VIEW dbo.BV14_Qty_Extremes_Category_Region
AS
SELECT
    p.PROD_CATEGORY      AS PROD_CATEGORY,
    co.COUNTRY_REGION,
    MAX(s.QUANTITY_SOLD) AS MAX_QTY_SINGLE_TRANSACTION,
    MIN(s.QUANTITY_SOLD) AS MIN_QTY_SINGLE_TRANSACTION
FROM dbo.sales_new AS s
INNER JOIN dbo.cust_new     AS c  ON s.CUST_ID    = c.CUST_ID
INNER JOIN dbo.country_new  AS co ON c.COUNTRY_ID = co.COUNTRY_ID
INNER JOIN dbo.products_new AS p  ON s.PROD_ID    = p.PROD_ID
WHERE s.SALE_DATE >= '20140101' AND s.SALE_DATE < '20150101'
GROUP BY p.PROD_CATEGORY, co.COUNTRY_REGION;
GO

/* Largest and smallest single-transaction quantity by category and region */
SELECT
    PROD_CATEGORY,
    COUNTRY_REGION,
    MAX_QTY_SINGLE_TRANSACTION,
    MIN_QTY_SINGLE_TRANSACTION
FROM dbo.BV14_Qty_Extremes_Category_Region
ORDER BY PROD_CATEGORY, COUNTRY_REGION;
GO

/* Demand peaks: top 10 category/region combinations by largest single transaction */
SELECT TOP (10)
    PROD_CATEGORY,
    COUNTRY_REGION,
    MAX_QTY_SINGLE_TRANSACTION
FROM dbo.BV14_Qty_Extremes_Category_Region
ORDER BY MAX_QTY_SINGLE_TRANSACTION DESC;
GO

/* Low-volume: 10 combinations with the lowest largest-single-transaction quantity */
SELECT TOP (10)
    PROD_CATEGORY,
    COUNTRY_REGION,
    MAX_QTY_SINGLE_TRANSACTION
FROM dbo.BV14_Qty_Extremes_Category_Region
ORDER BY MAX_QTY_SINGLE_TRANSACTION ASC;
GO

/* Verification 1: recompute from the base tables with a different method
   (ranked rows instead of GROUP BY) and compare with the view.
   Expect 0 rows in both directions. */
;WITH base AS (
    SELECT DISTINCT
        p.PROD_CATEGORY AS PROD_CATEGORY,
        co.COUNTRY_REGION,
        MAX(s.QUANTITY_SOLD) OVER (PARTITION BY p.PROD_CATEGORY, co.COUNTRY_REGION) AS MAX_QTY_SINGLE_TRANSACTION,
        MIN(s.QUANTITY_SOLD) OVER (PARTITION BY p.PROD_CATEGORY, co.COUNTRY_REGION) AS MIN_QTY_SINGLE_TRANSACTION
    FROM dbo.sales_new AS s
    INNER JOIN dbo.cust_new     AS c  ON s.CUST_ID    = c.CUST_ID
    INNER JOIN dbo.country_new  AS co ON c.COUNTRY_ID = co.COUNTRY_ID
    INNER JOIN dbo.products_new AS p  ON s.PROD_ID    = p.PROD_ID
    WHERE s.SALE_DATE >= '20140101' AND s.SALE_DATE < '20150101'
)
SELECT 'in base, not in view' AS issue, * FROM (SELECT * FROM base EXCEPT SELECT * FROM dbo.BV14_Qty_Extremes_Category_Region) AS a
UNION ALL
SELECT 'in view, not in base', * FROM (SELECT * FROM dbo.BV14_Qty_Extremes_Category_Region EXCEPT SELECT * FROM base) AS b;
GO

/* Verification 2: overall max/min across the view must equal the overall
   max/min of 2014 sales that join to a customer, country and product. */
SELECT 'view' AS source,
       MAX(MAX_QTY_SINGLE_TRANSACTION) AS overall_max,
       MIN(MIN_QTY_SINGLE_TRANSACTION) AS overall_min
FROM dbo.BV14_Qty_Extremes_Category_Region
UNION ALL
SELECT 'base tables',
       MAX(s.QUANTITY_SOLD),
       MIN(s.QUANTITY_SOLD)
FROM dbo.sales_new AS s
INNER JOIN dbo.cust_new     AS c  ON s.CUST_ID    = c.CUST_ID
INNER JOIN dbo.country_new  AS co ON c.COUNTRY_ID = co.COUNTRY_ID
INNER JOIN dbo.products_new AS p  ON s.PROD_ID    = p.PROD_ID
WHERE s.SALE_DATE >= '20140101' AND s.SALE_DATE < '20150101';
GO

/* Verification 3: Sanity check. */
SELECT * FROM dbo.BV14_Qty_Extremes_Category_Region
WHERE MIN_QTY_SINGLE_TRANSACTION > MAX_QTY_SINGLE_TRANSACTION;   -- min above max

SELECT * FROM dbo.BV14_Qty_Extremes_Category_Region
WHERE MAX_QTY_SINGLE_TRANSACTION IS NULL
   OR MIN_QTY_SINGLE_TRANSACTION IS NULL;                         -- no usable quantities
GO

/* Verification 4: 2014 sales lost by the joins (no matching customer, country or product).
   Expect 0. */
SELECT COUNT(*) AS sales_dropped_by_joins
FROM dbo.sales_new AS s
LEFT JOIN dbo.cust_new     AS c  ON s.CUST_ID    = c.CUST_ID
LEFT JOIN dbo.country_new  AS co ON c.COUNTRY_ID = co.COUNTRY_ID
LEFT JOIN dbo.products_new AS p  ON s.PROD_ID    = p.PROD_ID
WHERE s.SALE_DATE >= '20140101' AND s.SALE_DATE < '20150101'
  AND (c.CUST_ID IS NULL OR co.COUNTRY_ID IS NULL OR p.PROD_ID IS NULL);
GO

--BV15



/* BV15 (BQ15) – 2014 total revenue by sales channel class and month (standard view; INNER JOIN of sales_new and channels_new) */

CREATE OR ALTER VIEW dbo.BV15_Revenue_By_ChannelClass_Month
AS
SELECT
    ch.CHANNEL_CLASS,
    MONTH(s.SALE_DATE)                      AS SALE_MONTH,
    DATENAME(MONTH, s.SALE_DATE)            AS SALE_MONTH_NAME,
    SUM(s.QUANTITY_SOLD * s.UNIT_PRICE)     AS TOTAL_REVENUE
FROM dbo.sales_new AS s
INNER JOIN dbo.channels_new AS ch
        ON s.CHANNEL_ID = ch.CHANNEL_ID
WHERE s.SALE_DATE >= '20140101' AND s.SALE_DATE < '20150101'
GROUP BY ch.CHANNEL_CLASS, MONTH(s.SALE_DATE), DATENAME(MONTH, s.SALE_DATE);
GO

/* 2014 revenue by channel class and month */
SELECT
    CHANNEL_CLASS,
    SALE_MONTH,
    SALE_MONTH_NAME,
    TOTAL_REVENUE
FROM dbo.BV15_Revenue_By_ChannelClass_Month
ORDER BY SALE_MONTH, CHANNEL_CLASS;
GO

/* 2014 revenue per channel class, with each class's share of the year */
SELECT
    CHANNEL_CLASS,
    SUM(TOTAL_REVENUE) AS REVENUE_2014,
    CAST(100.0 * SUM(TOTAL_REVENUE)
         / NULLIF(SUM(SUM(TOTAL_REVENUE)) OVER (), 0) AS DECIMAL(5,2)) AS PCT_OF_2014_REVENUE
FROM dbo.BV15_Revenue_By_ChannelClass_Month
GROUP BY CHANNEL_CLASS
ORDER BY REVENUE_2014 DESC;
GO

/* Peak revenue month for each channel class */
SELECT CHANNEL_CLASS, SALE_MONTH, SALE_MONTH_NAME, TOTAL_REVENUE
FROM (
    SELECT *, RANK() OVER (PARTITION BY CHANNEL_CLASS ORDER BY TOTAL_REVENUE DESC) AS rnk
    FROM dbo.BV15_Revenue_By_ChannelClass_Month
) AS r
WHERE rnk = 1
ORDER BY CHANNEL_CLASS;
GO

/* Verification 1: grand total, view vs. base tables. Both rows must match. */
SELECT 'view' AS source, SUM(TOTAL_REVENUE) AS revenue
FROM dbo.BV15_Revenue_By_ChannelClass_Month
UNION ALL
SELECT 'base tables', SUM(s.QUANTITY_SOLD * s.UNIT_PRICE)
FROM dbo.sales_new AS s
INNER JOIN dbo.channels_new AS ch ON s.CHANNEL_ID = ch.CHANNEL_ID
WHERE s.SALE_DATE >= '20140101' AND s.SALE_DATE < '20150101';
GO

/* Verification 2: row-by-row comparison against an independent calculation
   (windowed sums instead of GROUP BY). Expect 0 rows. */
;WITH base AS (
    SELECT DISTINCT
        ch.CHANNEL_CLASS,
        MONTH(s.SALE_DATE) AS SALE_MONTH,
        SUM(s.QUANTITY_SOLD * s.UNIT_PRICE)
            OVER (PARTITION BY ch.CHANNEL_CLASS, MONTH(s.SALE_DATE)) AS TOTAL_REVENUE
    FROM dbo.sales_new AS s
    INNER JOIN dbo.channels_new AS ch ON s.CHANNEL_ID = ch.CHANNEL_ID
    WHERE s.SALE_DATE >= '20140101' AND s.SALE_DATE < '20150101'
)
SELECT 'in base, not in view' AS issue, * FROM
    (SELECT CHANNEL_CLASS, SALE_MONTH, TOTAL_REVENUE FROM base
     EXCEPT
     SELECT CHANNEL_CLASS, SALE_MONTH, TOTAL_REVENUE FROM dbo.BV15_Revenue_By_ChannelClass_Month) AS a
UNION ALL
SELECT 'in view, not in base', * FROM
    (SELECT CHANNEL_CLASS, SALE_MONTH, TOTAL_REVENUE FROM dbo.BV15_Revenue_By_ChannelClass_Month
     EXCEPT
     SELECT CHANNEL_CLASS, SALE_MONTH, TOTAL_REVENUE FROM base) AS b;
GO

/* Verification 3: months present, all within 1-12 and none outside 2014. Months with no sales for a class should not appear. */
SELECT MIN(SALE_MONTH) AS first_month,
       MAX(SALE_MONTH) AS last_month,
       COUNT(DISTINCT SALE_MONTH) AS distinct_months
FROM dbo.BV15_Revenue_By_ChannelClass_Month;

SELECT COUNT(*) AS sales_outside_2014_in_scope
FROM dbo.sales_new
WHERE SALE_DATE < '20140101' OR SALE_DATE >= '20150101';   -- for reference only
GO

/* Verification 4: 2014 sales lost by the INNER JOIN (no matching channel). Expect 0. */
SELECT COUNT(*) AS sales_dropped_by_join
FROM dbo.sales_new AS s
LEFT JOIN dbo.channels_new AS ch ON s.CHANNEL_ID = ch.CHANNEL_ID
WHERE s.SALE_DATE >= '20140101' AND s.SALE_DATE < '20150101'
  AND ch.CHANNEL_ID IS NULL;
GO

/* Verification 5: NULL revenue rows (NULL quantity or price). Expect 0. */
SELECT COUNT(*) AS sales_with_null_amount
FROM dbo.sales_new
WHERE SALE_DATE >= '20140101' AND SALE_DATE < '20150101'
  AND (QUANTITY_SOLD IS NULL OR UNIT_PRICE IS NULL);
GO

--BV16



/* Column check: confirm the promo_new / sales_new column names (expect no MISSING) */
SELECT t.TABLE_NAME, t.COLUMN_NAME,
       CASE WHEN c.COLUMN_NAME IS NULL THEN 'MISSING' ELSE 'ok' END AS status
FROM (VALUES
    ('sales_new','PROMO_ID'), ('sales_new','SALE_DATE'),
    ('sales_new','QUANTITY_SOLD'), ('sales_new','UNIT_PRICE'),
    ('promo_new','PROMO_ID'), ('promo_new','PROMO_NAME'),
    ('promo_new','PROMO_CATEGORY'), ('promo_new','PROMO_COST')
) AS t(TABLE_NAME, COLUMN_NAME)
LEFT JOIN INFORMATION_SCHEMA.COLUMNS c
       ON c.TABLE_SCHEMA = 'dbo'
      AND c.TABLE_NAME   = t.TABLE_NAME
      AND c.COLUMN_NAME  = t.COLUMN_NAME;
GO

/* BV16 (BQ16) – 2014 transactions, revenue and promotion cost by promotion category (standard view; INNER JOIN of sales_new and promo_new). Sales are totalled per promotion first, so each promotion's cost is counted once. */
CREATE OR ALTER VIEW dbo.BV16_Promotion_Performance_Cost
AS
SELECT
    pm.PROMO_CATEGORY,
    COUNT(*)            AS PROMOTIONS_WITH_SALES,
    SUM(x.TXN_COUNT)    AS TRANSACTION_COUNT,
    SUM(x.REVENUE)      AS TOTAL_REVENUE,
    SUM(pm.PROMO_COST)  AS TOTAL_PROMO_COST
FROM (
    SELECT
        s.PROMO_ID,
        COUNT(*)                          AS TXN_COUNT,
        SUM(s.QUANTITY_SOLD * s.UNIT_PRICE) AS REVENUE
    FROM dbo.sales_new AS s
    WHERE s.SALE_DATE >= '20140101' AND s.SALE_DATE < '20150101'
    GROUP BY s.PROMO_ID
) AS x
INNER JOIN dbo.promo_new AS pm
        ON x.PROMO_ID = pm.PROMO_ID
GROUP BY pm.PROMO_CATEGORY;
GO

/* 2014 transactions, revenue and cost by promotion category */
SELECT
    PROMO_CATEGORY,
    PROMOTIONS_WITH_SALES,
    TRANSACTION_COUNT,
    TOTAL_REVENUE,
    TOTAL_PROMO_COST
FROM dbo.BV16_Promotion_Performance_Cost
ORDER BY TOTAL_REVENUE DESC;
GO

/* Revenue per transaction, revenue per cost dollar, cost per transaction */
SELECT
    PROMO_CATEGORY,
    TRANSACTION_COUNT,
    TOTAL_REVENUE,
    TOTAL_PROMO_COST,
    CAST(TOTAL_REVENUE / NULLIF(TRANSACTION_COUNT, 0)  AS DECIMAL(18,2)) AS REVENUE_PER_TRANSACTION,
    CAST(TOTAL_REVENUE / NULLIF(TOTAL_PROMO_COST, 0)   AS DECIMAL(18,2)) AS REVENUE_PER_COST_DOLLAR,
    CAST(TOTAL_PROMO_COST / NULLIF(TRANSACTION_COUNT, 0) AS DECIMAL(18,2)) AS COST_PER_TRANSACTION
FROM dbo.BV16_Promotion_Performance_Cost
ORDER BY REVENUE_PER_COST_DOLLAR DESC;
GO

/* Cost of each promotion, with its 2014 transactions and revenue */
SELECT
    pm.PROMO_CATEGORY,
    pm.PROMO_ID,
    pm.PROMO_NAME,
    pm.PROMO_COST,
    COUNT(*)                            AS TRANSACTION_COUNT,
    SUM(s.QUANTITY_SOLD * s.UNIT_PRICE) AS TOTAL_REVENUE
FROM dbo.sales_new AS s
INNER JOIN dbo.promo_new AS pm ON s.PROMO_ID = pm.PROMO_ID
WHERE s.SALE_DATE >= '20140101' AND s.SALE_DATE < '20150101'
GROUP BY pm.PROMO_CATEGORY, pm.PROMO_ID, pm.PROMO_NAME, pm.PROMO_COST
ORDER BY pm.PROMO_CATEGORY, TOTAL_REVENUE DESC;
GO

/* Verification 1: grand totals, view vs. base tables. Both rows must match. Base cost is taken once per distinct promotion that had 2014 sales. */
SELECT 'view' AS source,
       SUM(TRANSACTION_COUNT) AS txns,
       SUM(TOTAL_REVENUE)     AS revenue,
       SUM(TOTAL_PROMO_COST)  AS promo_cost
FROM dbo.BV16_Promotion_Performance_Cost
UNION ALL
SELECT 'base tables',
       (SELECT COUNT(*)
          FROM dbo.sales_new AS s
          INNER JOIN dbo.promo_new AS pm ON s.PROMO_ID = pm.PROMO_ID
         WHERE s.SALE_DATE >= '20140101' AND s.SALE_DATE < '20150101'),
       (SELECT SUM(s.QUANTITY_SOLD * s.UNIT_PRICE)
          FROM dbo.sales_new AS s
          INNER JOIN dbo.promo_new AS pm ON s.PROMO_ID = pm.PROMO_ID
         WHERE s.SALE_DATE >= '20140101' AND s.SALE_DATE < '20150101'),
       (SELECT SUM(pm.PROMO_COST)
          FROM dbo.promo_new AS pm
         WHERE EXISTS (SELECT 1 FROM dbo.sales_new AS s
                        WHERE s.PROMO_ID = pm.PROMO_ID
                          AND s.SALE_DATE >= '20140101' AND s.SALE_DATE < '20150101'));
GO

/* Verification 2: Total whenever a promotion has more than one sale. */
SELECT
    SUM(pm.PROMO_COST) AS naive_overstated_cost,
    (SELECT SUM(TOTAL_PROMO_COST) FROM dbo.BV16_Promotion_Performance_Cost) AS correct_cost
FROM dbo.sales_new AS s
INNER JOIN dbo.promo_new AS pm ON s.PROMO_ID = pm.PROMO_ID
WHERE s.SALE_DATE >= '20140101' AND s.SALE_DATE < '20150101';
GO

/* Verification 3: Row-by-row category check against the promotion-level detail. */
;WITH detail AS (
    SELECT pm.PROMO_CATEGORY,
           COUNT(*) AS TRANSACTION_COUNT,
           SUM(s.QUANTITY_SOLD * s.UNIT_PRICE) AS TOTAL_REVENUE
    FROM dbo.sales_new AS s
    INNER JOIN dbo.promo_new AS pm ON s.PROMO_ID = pm.PROMO_ID
    WHERE s.SALE_DATE >= '20140101' AND s.SALE_DATE < '20150101'
    GROUP BY pm.PROMO_CATEGORY
)
SELECT 'in detail, not in view' AS issue, * FROM
    (SELECT PROMO_CATEGORY, TRANSACTION_COUNT, TOTAL_REVENUE FROM detail
     EXCEPT
     SELECT PROMO_CATEGORY, TRANSACTION_COUNT, TOTAL_REVENUE FROM dbo.BV16_Promotion_Performance_Cost) AS a
UNION ALL
SELECT 'in view, not in detail', * FROM
    (SELECT PROMO_CATEGORY, TRANSACTION_COUNT, TOTAL_REVENUE FROM dbo.BV16_Promotion_Performance_Cost
     EXCEPT
     SELECT PROMO_CATEGORY, TRANSACTION_COUNT, TOTAL_REVENUE FROM detail) AS b;
GO

/* Verification 4: 2014 sales not counted, split by reason. */
SELECT
    SUM(CASE WHEN s.PROMO_ID IS NULL THEN 1 ELSE 0 END) AS sales_without_promotion,   -- expected, not an error
    SUM(CASE WHEN s.PROMO_ID IS NOT NULL AND pm.PROMO_ID IS NULL THEN 1 ELSE 0 END)
        AS sales_with_unmatched_promo_id                                              -- expect 0
FROM dbo.sales_new AS s
LEFT JOIN dbo.promo_new AS pm ON s.PROMO_ID = pm.PROMO_ID
WHERE s.SALE_DATE >= '20140101' AND s.SALE_DATE < '20150101';
GO

/* Verification 5: NULL promotion costs */
SELECT COUNT(*) AS promotions_with_null_cost
FROM dbo.promo_new
WHERE PROMO_COST IS NULL;
GO


--BV17

CREATE OR ALTER VIEW BV17_Actual_Discount_Discount_Rate AS

SELECT
    sales.SALESTRANS_ID,
    sales.QUANTITY_SOLD,
    sales.UNIT_PRICE,
    sales.PROD_ID,
    prod.PROD_LIST_PRICE,
    (sales.UNIT_PRICE * sales.QUANTITY_SOLD) AS AMOUNT_SOLD,
    (prod.PROD_LIST_PRICE - sales.UNIT_PRICE) AS DISCOUNT,
    ((prod.PROD_LIST_PRICE - sales.UNIT_PRICE) * 100 / prod.PROD_LIST_PRICE) AS DISCOUNT_RATE
FROM sales_new as sales
JOIN products_new as prod
ON sales.PROD_ID = prod.PROD_ID

GO

SELECT * FROM BV17_Actual_Discount_Discount_Rate    

--Users

--Security access, accounts and mappings


/* Check if user exists and if not create   */
IF DATABASE_PRINCIPAL_ID('U01') IS NULL CREATE USER U01 WITHOUT LOGIN;  -- Sales Manager
IF DATABASE_PRINCIPAL_ID('U02') IS NULL CREATE USER U02 WITHOUT LOGIN;  -- Accountant / Finance
IF DATABASE_PRINCIPAL_ID('U03') IS NULL CREATE USER U03 WITHOUT LOGIN;  -- Marketing Manager
IF DATABASE_PRINCIPAL_ID('U04') IS NULL CREATE USER U04 WITHOUT LOGIN;  -- Inventory / Product Manager
IF DATABASE_PRINCIPAL_ID('U05') IS NULL CREATE USER U05 WITHOUT LOGIN;  -- Executive / Senior Manager
GO

/* ---------------------------------------------------------------------
   U01 – Sales Manager: read-only
   --------------------------------------------------------------------- */
GRANT SELECT ON dbo.BV01_MultiChannel_Customers          TO U01;
GRANT SELECT ON dbo.BV02_Sales_By_Region_Category        TO U01;
GRANT SELECT ON dbo.BV02_Sales_By_Region_Category_IDX    TO U01;
GRANT SELECT ON dbo.BV11_Sales_With_Channel              TO U01;
GRANT SELECT ON dbo.BV17_Actual_Discount_Discount_Rate   TO U01;

/* ---------------------------------------------------------------------
   U02 – Accountant / Finance: read + record payments (BV04 updates PAYMENT_DATE)
   --------------------------------------------------------------------- */
GRANT SELECT  ON dbo.BV03_Customer_Payment_Status        TO U02;
GRANT SELECT  ON dbo.BV15_Revenue_By_ChannelClass_Month  TO U02;
GRANT SELECT ON dbo.BV04_Record_Payment                 TO U02;
GRANT SELECT, UPDATE (PAYMENT_DATE) ON dbo.sales_new     TO U02;
GRANT SELECT ON dbo.BV17_Actual_Discount_Discount_Rate   TO U02;

/* ---------------------------------------------------------------------
   U03 – Marketing Manager: read + extend promotions (BV06 updates PROMO_END_DATE)
   --------------------------------------------------------------------- */
GRANT SELECT  ON dbo.BV05_Promotion_Sales                TO U03;
GRANT SELECT  ON dbo.BV16_Promotion_Performance_Cost     TO U03;
GRANT EXECUTE ON dbo.BV06_Extend_Promotion               TO U03;
GRANT SELECT, UPDATE (PROMO_END_DATE) ON dbo.promo_new   TO U03;

/* ---------------------------------------------------------------------
   U04 – Inventory / Product Manager: read + delete unsold products (BV08)
   --------------------------------------------------------------------- */
GRANT SELECT  ON dbo.BV07_Products_Stopped_Selling       TO U04;
GRANT SELECT  ON dbo.BV13_Units_By_Category_Subregion    TO U04;
GRANT SELECT  ON dbo.BV13_Units_By_Category_Subregion_IDX TO U04;
GRANT SELECT  ON dbo.BV14_Qty_Extremes_Category_Region   TO U04;
GRANT EXECUTE ON dbo.BV08_Delete_Unsold_Products         TO U04;
GRANT SELECT, DELETE ON dbo.products_new                 TO U04;
GRANT SELECT ON dbo.sales_new                            TO U04;   -- BV08 checks sales with NOT EXISTS

/* ---------------------------------------------------------------------
   U05 – Executive / Senior Manager: read-only
   --------------------------------------------------------------------- */
GRANT SELECT ON dbo.BV09_Monthly_Revenue_Region_Channel  TO U05;
GRANT SELECT ON dbo.BV10_HighValue_Slow_Shipments        TO U05;
GRANT SELECT ON dbo.BV12_Channels_HighValue_Q4           TO U05;
GO

/* ---------------------------------------------------------------------
   Verification 1: list every permission granted to U01–U05
   --------------------------------------------------------------------- */
SELECT  u.name                AS db_user,
        p.permission_name,
        o.name                AS object_name,
        o.type_desc           AS object_type,
        c.name                AS column_name        -- filled for column-level grants
FROM sys.database_permissions AS p
JOIN sys.database_principals  AS u ON u.principal_id = p.grantee_principal_id
JOIN sys.objects              AS o ON o.object_id    = p.major_id
LEFT JOIN sys.columns         AS c ON c.object_id    = p.major_id AND c.column_id = p.minor_id AND p.minor_id > 0
WHERE u.name IN ('U01','U02','U03','U04','U05')
  AND p.state_desc = 'GRANT'
ORDER BY u.name, o.name, p.permission_name;
GO

/* Verification 2: test as U01 – allowed view works, base table is blocked */
EXECUTE AS USER = 'U01';
SELECT TOP (5) * FROM dbo.BV11_Sales_With_Channel;          -- expect rows
BEGIN TRY
    SELECT TOP (1) * FROM dbo.cust_new;                     -- expect permission denied
    PRINT 'UNEXPECTED: U01 can read cust_new';
END TRY
BEGIN CATCH
    PRINT 'OK – blocked: ' + ERROR_MESSAGE();
END CATCH;
REVERT;
GO

