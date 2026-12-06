-- BV06: Products sold in Jan-Jun 2014 but not in Jul-Dec 2014 (U04 Inventory / Product Manager)
CREATE OR ALTER VIEW BV06_Products_Stopped_Selling
AS
    -- sold in the first half of 2014
    SELECT PROD_ID
    FROM   SALES_TRANSACTION
    WHERE  SALE_DATE BETWEEN '2014-01-01' AND '2014-06-30'

    EXCEPT

    -- sold in the second half of 2014
    SELECT PROD_ID
    FROM   SALES_TRANSACTION
    WHERE  SALE_DATE BETWEEN '2014-07-01' AND '2014-12-31';
GO

SELECT * FROM BV06_Products_Stopped_Selling;
