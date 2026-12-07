/* =====================================================================
   BV11: 2014 units sold and transactions by product category and
         subregion (U04 Inventory / Product Manager)
   ===================================================================== */
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
GO

CREATE OR ALTER VIEW dbo.BV11_Units_By_Category_Subregion
WITH SCHEMABINDING
AS
SELECT
    p.PROD_CATEGORY,
    co.COUNTRY_SUBREGION,
    SUM(ISNULL(s.QUANTITY_SOLD, 0)) AS TOTAL_UNITS_SOLD,
    COUNT_BIG(*)                    AS TRANSACTION_COUNT
FROM dbo.SALES_TRANSACTION AS s
JOIN dbo.CUSTOMER       AS c  ON c.CUST_ID              = s.CUST_ID
JOIN dbo.STATE_PROVINCE AS sp ON sp.CUST_STATE_PROVINCE = c.CUST_STATE_PROVINCE
JOIN dbo.COUNTRY        AS co ON co.COUNTRY_ID          = sp.COUNTRY_ID
JOIN dbo.PRODUCT        AS p  ON p.PROD_ID              = s.PROD_ID
WHERE s.SALE_DATE >= CONVERT(DATE, '20140101', 112)
  AND s.SALE_DATE <  CONVERT(DATE, '20150101', 112)
GROUP BY p.PROD_CATEGORY, co.COUNTRY_SUBREGION;
GO

CREATE UNIQUE CLUSTERED INDEX IXV_BV11
    ON dbo.BV11_Units_By_Category_Subregion (PROD_CATEGORY, COUNTRY_SUBREGION);
GO

SELECT * FROM dbo.BV11_Units_By_Category_Subregion WITH (NOEXPAND)
ORDER BY PROD_CATEGORY, COUNTRY_SUBREGION;
