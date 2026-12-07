
/* =====================================================================
   TESTS
   ===================================================================== */

SELECT * FROM dbo.BV02_Sales_By_Region_Category WITH (NOEXPAND)
ORDER BY COUNTRY_REGION, COUNTRY_NAME, PROD_CATEGORY;
-- Final set: 2.97414
-- "root SELECT" Estimated Subtree Cost: 0.00337

SELECT * FROM dbo.BV03_Customer_Late_Payment_Status WITH (NOEXPAND)
ORDER BY DAYS_TO_PAY DESC;
-- Final set: 13.442  (logical reads: SALES 3,677 + CUSTOMER 823)
-- "root SELECT" Estimated Subtree Cost: 0.0317148

SELECT * FROM dbo.BV07_Monthly_Revenue_Region_Channel WITH (NOEXPAND)
ORDER BY SALE_MONTH, COUNTRY_REGION, CHANNEL_CLASS;
-- Final set: 4.17065
-- "root SELECT" Estimated Subtree Cost: 0.00418444

SELECT * FROM dbo.BV08_HighValue_Slow_Shipments WITH (NOEXPAND)
ORDER BY DAYS_TO_SHIP DESC, AMOUNT_SOLD DESC;
-- Final set: 8.76259
-- "root SELECT" Estimated Subtree Cost: 0.00989323

SELECT * FROM dbo.BV11_Units_By_Category_Subregion WITH (NOEXPAND)
ORDER BY PROD_CATEGORY, COUNTRY_SUBREGION;
-- Final set: 3.76053
-- "root SELECT" Estimated Subtree Cost: 0.0033271


-- Retest Statistics
SET STATISTICS IO ON;

SELECT * FROM dbo.BV03_Customer_Late_Payment_Status WITH (NOEXPAND)
ORDER BY DAYS_TO_PAY DESC;

SELECT * FROM dbo.BV08_HighValue_Slow_Shipments WITH (NOEXPAND)
ORDER BY DAYS_TO_SHIP DESC, AMOUNT_SOLD DESC;

SET STATISTICS IO OFF;

10:28:12 PM
Started executing query at  Line 182
(5646 rows affected)
Table 'BV03_Customer_Late_Payment_Status'. Scan count 1, logical reads 33, physical reads 0, page server reads 0, read-ahead reads 0, page server read-ahead reads 0, lob logical reads 0, lob physical reads 0, lob page server reads 0, lob read-ahead reads 0, lob page server read-ahead reads 0.
(623 rows affected)
Table 'BV08_HighValue_Slow_Shipments'. Scan count 1, logical reads 11, physical reads 0, page server reads 0, read-ahead reads 0, page server read-ahead reads 0, lob logical reads 0, lob physical reads 0, lob page server reads 0, lob read-ahead reads 0, lob page server read-ahead reads 0.
10:28:12 PM
Total execution time: 00:00:00.045
