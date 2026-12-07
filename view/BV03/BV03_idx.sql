/* =====================================================================
   BV03: Sales paid 7 or more days after the sale (U02 Accountant / Finance)
   ===================================================================== */
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
GO

CREATE OR ALTER VIEW dbo.BV03_Customer_Late_Payment_Status
WITH SCHEMABINDING
AS
SELECT
    c.CUST_ID,
    c.CUST_FIRST_NAME + ' ' + c.CUST_LAST_NAME  AS FULLNAME,
    s.SALESTRANS_ID,
    s.SALE_DATE,
    s.PAYMENT_DATE,
    DATEDIFF(DAY, s.SALE_DATE, s.PAYMENT_DATE)  AS DAYS_TO_PAY
FROM dbo.SALES_TRANSACTION AS s
JOIN dbo.CUSTOMER          AS c ON c.CUST_ID = s.CUST_ID
WHERE DATEDIFF(DAY, s.SALE_DATE, s.PAYMENT_DATE) >= 7;
GO

CREATE UNIQUE CLUSTERED INDEX IXV_BV03
    ON dbo.BV03_Customer_Late_Payment_Status (DAYS_TO_PAY DESC, SALESTRANS_ID);
GO

SELECT * FROM dbo.BV03_Customer_Late_Payment_Status WITH (NOEXPAND)
ORDER BY DAYS_TO_PAY DESC;
