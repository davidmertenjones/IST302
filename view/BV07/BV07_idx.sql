/* =====================================================================
   BV07: 2014 monthly revenue, units and transactions by region and
         channel class (U05 Executive / Senior Manager)
   ===================================================================== */
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
GO

CREATE OR ALTER VIEW dbo.BV07_Monthly_Revenue_Region_Channel
WITH SCHEMABINDING
AS
SELECT
    MONTH(s.SALE_DATE)                             AS SALE_MONTH,
    sr.COUNTRY_REGION,
    ch.CHANNEL_CLASS,
    SUM(ISNULL(s.QUANTITY_SOLD * s.UNIT_PRICE, 0)) AS TOTAL_REVENUE,
    SUM(s.QUANTITY_SOLD)                           AS TOTAL_UNITS,
    COUNT_BIG(*)                                   AS TRANSACTION_COUNT
FROM dbo.SALES_TRANSACTION AS s
JOIN dbo.CUSTOMER       AS c  ON c.CUST_ID              = s.CUST_ID
JOIN dbo.STATE_PROVINCE AS sp ON sp.CUST_STATE_PROVINCE = c.CUST_STATE_PROVINCE
JOIN dbo.COUNTRY        AS co ON co.COUNTRY_ID          = sp.COUNTRY_ID
JOIN dbo.SUBREGION      AS sr ON sr.COUNTRY_SUBREGION   = co.COUNTRY_SUBREGION
JOIN dbo.CHANNEL        AS ch ON ch.CHANNEL_ID          = s.CHANNEL_ID
WHERE s.SALE_DATE >= CONVERT(DATE, '20140101', 112)
  AND s.SALE_DATE <  CONVERT(DATE, '20150101', 112)
GROUP BY MONTH(s.SALE_DATE), sr.COUNTRY_REGION, ch.CHANNEL_CLASS;
GO

CREATE UNIQUE CLUSTERED INDEX IXV_BV07
    ON dbo.BV07_Monthly_Revenue_Region_Channel (SALE_MONTH, COUNTRY_REGION, CHANNEL_CLASS);
GO

SELECT * FROM dbo.BV07_Monthly_Revenue_Region_Channel WITH (NOEXPAND)
ORDER BY SALE_MONTH, COUNTRY_REGION, CHANNEL_CLASS;
