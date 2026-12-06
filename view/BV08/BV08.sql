-- BV08: High-value 2014 sales that were slow to ship (U05 Executive / Senior Manager)
CREATE OR ALTER VIEW BV08_HighValue_Slow_Shipments
AS
    SELECT
        s.SALESTRANS_ID,
        s.SALE_DATE,
        s.SHIPPING_DATE,
        DATEDIFF(DAY, s.SALE_DATE, s.SHIPPING_DATE) AS DAYS_TO_SHIP,
        s.QUANTITY_SOLD * s.UNIT_PRICE              AS AMOUNT_SOLD,
        c.CUST_ID,
        c.CUST_FIRST_NAME + ' ' + c.CUST_LAST_NAME  AS CUSTOMER_NAME,
        co.COUNTRY_NAME,
        p.PROD_ID,
        p.PROD_DESC
    FROM SALES_TRANSACTION AS s
    JOIN CUSTOMER          AS c  ON c.CUST_ID              = s.CUST_ID
    JOIN STATE_PROVINCE    AS sp ON sp.CUST_STATE_PROVINCE = c.CUST_STATE_PROVINCE
    JOIN COUNTRY           AS co ON co.COUNTRY_ID          = sp.COUNTRY_ID
    JOIN PRODUCT           AS p  ON p.PROD_ID              = s.PROD_ID
    WHERE s.SALE_DATE BETWEEN '2014-01-01' AND '2014-12-31'
      AND s.QUANTITY_SOLD * s.UNIT_PRICE > 1000
      AND DATEDIFF(DAY, s.SALE_DATE, s.SHIPPING_DATE) > 2;
GO

SELECT *
FROM BV08_HighValue_Slow_Shipments
ORDER BY DAYS_TO_SHIP DESC, AMOUNT_SOLD DESC;
