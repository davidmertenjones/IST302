SET STATISTICS IO ON;
SELECT * FROM dbo.BV03_Customer_Late_Payment_Status ORDER BY DAYS_TO_PAY DESC;
SELECT * FROM dbo.BV09_Sales_With_Channel ORDER BY SALE_DATE, SALESTRANS_ID;
SET STATISTICS IO OFF;
-- Messages tab: note "logical reads" for SALES_TRANSACTION and CUSTOMER


9:21:03 PM
Started executing query at  Line 1
(5646 rows affected)
Table 'CUSTOMER'. Scan count 3, logical reads 823, physical reads 0, page server reads 0, read-ahead reads 0, page server read-ahead reads 0, lob logical reads 0, lob physical reads 0, lob page server reads 0, lob read-ahead reads 0, lob page server read-ahead reads 0.
Table 'SALES_TRANSACTION'. Scan count 3, logical reads 3677, physical reads 0, page server reads 0, read-ahead reads 0, page server read-ahead reads 0, lob logical reads 0, lob physical reads 0, lob page server reads 0, lob read-ahead reads 0, lob page server read-ahead reads 0.
Table 'Worktable'. Scan count 0, logical reads 0, physical reads 0, page server reads 0, read-ahead reads 0, page server read-ahead reads 0, lob logical reads 0, lob physical reads 0, lob page server reads 0, lob read-ahead reads 0, lob page server read-ahead reads 0.
Table 'Workfile'. Scan count 0, logical reads 0, physical reads 0, page server reads 0, read-ahead reads 0, page server read-ahead reads 0, lob logical reads 0, lob physical reads 0, lob page server reads 0, lob read-ahead reads 0, lob page server read-ahead reads 0.
(232276 rows affected)
Table 'CHANNEL'. Scan count 1, logical reads 2, physical reads 0, page server reads 0, read-ahead reads 0, page server read-ahead reads 0, lob logical reads 0, lob physical reads 0, lob page server reads 0, lob read-ahead reads 0, lob page server read-ahead reads 0.
Table 'Worktable'. Scan count 0, logical reads 0, physical reads 0, page server reads 0, read-ahead reads 0, page server read-ahead reads 0, lob logical reads 0, lob physical reads 0, lob page server reads 0, lob read-ahead reads 0, lob page server read-ahead reads 0.
Table 'SALES_TRANSACTION'. Scan count 5, logical reads 1112, physical reads 0, page server reads 0, read-ahead reads 0, page server read-ahead reads 0, lob logical reads 0, lob physical reads 0, lob page server reads 0, lob read-ahead reads 0, lob page server read-ahead reads 0.
Table 'Worktable'. Scan count 0, logical reads 0, physical reads 0, page server reads 0, read-ahead reads 0, page server read-ahead reads 0, lob logical reads 0, lob physical reads 0, lob page server reads 0, lob read-ahead reads 0, lob page server read-ahead reads 0.
9:21:05 PM
Total execution time: 00:00:01.543


DROP INDEX IF EXISTS IX_SALES_DATE_COVER ON dbo.SALES_TRANSACTION;
DROP INDEX IF EXISTS IX_SALES_CHANNEL_DATE ON dbo.SALES_TRANSACTION;
DROP INDEX IF EXISTS IX_SALES_CUST ON dbo.SALES_TRANSACTION;
DROP INDEX IF EXISTS IX_SALES_PROMO ON dbo.SALES_TRANSACTION;
DROP INDEX IF EXISTS IX_CUSTOMER_CUST_STATE ON dbo.CUSTOMER;
GO

9:23:37 PM
Started executing query at  Line 1
(5646 rows affected)
Table 'CUSTOMER'. Scan count 3, logical reads 977, physical reads 0, page server reads 0, read-ahead reads 0, page server read-ahead reads 0, lob logical reads 0, lob physical reads 0, lob page server reads 0, lob read-ahead reads 0, lob page server read-ahead reads 0.
Table 'SALES_TRANSACTION'. Scan count 3, logical reads 3677, physical reads 0, page server reads 0, read-ahead reads 0, page server read-ahead reads 0, lob logical reads 0, lob physical reads 0, lob page server reads 0, lob read-ahead reads 0, lob page server read-ahead reads 0.
Table 'Worktable'. Scan count 0, logical reads 0, physical reads 0, page server reads 0, read-ahead reads 0, page server read-ahead reads 0, lob logical reads 0, lob physical reads 0, lob page server reads 0, lob read-ahead reads 0, lob page server read-ahead reads 0.
Table 'Worktable'. Scan count 0, logical reads 0, physical reads 0, page server reads 0, read-ahead reads 0, page server read-ahead reads 0, lob logical reads 0, lob physical reads 0, lob page server reads 0, lob read-ahead reads 0, lob page server read-ahead reads 0.
(232276 rows affected)
Table 'SALES_TRANSACTION'. Scan count 3, logical reads 3677, physical reads 0, page server reads 0, read-ahead reads 0, page server read-ahead reads 0, lob logical reads 0, lob physical reads 0, lob page server reads 0, lob read-ahead reads 0, lob page server read-ahead reads 0.
Table 'CHANNEL'. Scan count 2, logical reads 4, physical reads 0, page server reads 0, read-ahead reads 0, page server read-ahead reads 0, lob logical reads 0, lob physical reads 0, lob page server reads 0, lob read-ahead reads 0, lob page server read-ahead reads 0.
Table 'Worktable'. Scan count 0, logical reads 0, physical reads 0, page server reads 0, read-ahead reads 0, page server read-ahead reads 0, lob logical reads 0, lob physical reads 0, lob page server reads 0, lob read-ahead reads 0, lob page server read-ahead reads 0.
9:23:38 PM
Total execution time: 00:00:01.084

DROP INDEX IF EXISTS IX_SALES_CUST ON dbo.SALES_TRANSACTION;
CREATE NONCLUSTERED INDEX IX_SALES_CUST
    ON dbo.SALES_TRANSACTION (CUST_ID, SALE_DATE, CHANNEL_ID)
    INCLUDE (PROD_ID, QUANTITY_SOLD, UNIT_PRICE);

SELECT * FROM dbo.BV02_Sales_By_Region_Category
ORDER BY COUNTRY_REGION, COUNTRY_NAME, PROD_CATEGORY;

2.97414

SELECT *
FROM dbo.BV07_Monthly_Revenue_Region_Channel
ORDER BY SALE_MONTH, COUNTRY_REGION, CHANNEL_CLASS;

4.17065

DROP INDEX IF EXISTS IX_CUSTOMER_CUST_STATE ON dbo.CUSTOMER;
CREATE NONCLUSTERED INDEX IX_CUSTOMER_CUST_STATE
    ON dbo.CUSTOMER (CUST_ID, CUST_STATE_PROVINCE);

SELECT * FROM dbo.BV02_Sales_By_Region_Category
ORDER BY COUNTRY_REGION, COUNTRY_NAME, PROD_CATEGORY;

2.89266

SELECT *
FROM dbo.BV07_Monthly_Revenue_Region_Channel
ORDER BY SALE_MONTH, COUNTRY_REGION, CHANNEL_CLASS;

4.08917

SELECT *
FROM dbo.BV08_HighValue_Slow_Shipments
ORDER BY DAYS_TO_SHIP DESC, AMOUNT_SOLD DESC;

9.24556

SELECT *
FROM dbo.BV11_Units_By_Category_Subregion
ORDER BY PROD_CATEGORY, COUNTRY_SUBREGION;

3.67905

SELECT * FROM dbo.BV12_Qty_Extremes_Category_Region ORDER BY PROD_CATEGORY, COUNTRY_REGION;

4.07369
