SET NOCOUNT ON;
SET XACT_ABORT OFF;
BEGIN TRANSACTION;

DECLARE @id          INT = (SELECT ISNULL(MAX(SALESTRANS_ID), 0) + 1 FROM SALES_TRANSACTION);  -- unused ID
DECLARE @existing_id INT = (SELECT MIN(SALESTRANS_ID) FROM SALES_TRANSACTION);                -- loaded ID
DECLARE @cust        INT = (SELECT MIN(CUST_ID)    FROM CUSTOMER);
DECLARE @prod        INT = (SELECT MIN(PROD_ID)    FROM PRODUCT);
DECLARE @chan        INT = (SELECT MIN(CHANNEL_ID) FROM CHANNEL);
DECLARE @promo       INT = (SELECT MIN(PROMO_ID)   FROM PROMOTION);

/* ---------------- Positive tests ---------------- */

-- P1: fully valid, shipped and paid sale
BEGIN TRY
    INSERT INTO SALES_TRANSACTION (SALESTRANS_ID, SALE_DATE, SHIPPING_DATE, PAYMENT_DATE,
        QUANTITY_SOLD, UNIT_PRICE, CUST_ID, PROD_ID, CHANNEL_ID, PROMO_ID)
    VALUES (@id, '2014-05-01', '2014-05-04', '2014-05-20', 2, 49.99, @cust, @prod, @chan, @promo);
    PRINT 'PASS  P1: valid sale accepted';
END TRY
BEGIN CATCH
    PRINT 'FAIL  P1: valid sale rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- P2: open sale, not yet shipped or paid (NULL dates allowed)
BEGIN TRY
    INSERT INTO SALES_TRANSACTION (SALESTRANS_ID, SALE_DATE, SHIPPING_DATE, PAYMENT_DATE,
        QUANTITY_SOLD, UNIT_PRICE, CUST_ID, PROD_ID, CHANNEL_ID, PROMO_ID)
    VALUES (@id + 1, '2014-12-30', NULL, NULL, 1, 199.99, @cust, @prod, @chan, @promo);
    PRINT 'PASS  P2: open sale with NULL ship/pay dates accepted';
END TRY
BEGIN CATCH
    PRINT 'FAIL  P2: open sale rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- P3: boundary values (shipped and paid on sale day, quantity 0, price 0)
BEGIN TRY
    INSERT INTO SALES_TRANSACTION (SALESTRANS_ID, SALE_DATE, SHIPPING_DATE, PAYMENT_DATE,
        QUANTITY_SOLD, UNIT_PRICE, CUST_ID, PROD_ID, CHANNEL_ID, PROMO_ID)
    VALUES (@id + 2, '2014-08-15', '2014-08-15', '2014-08-15', 0, 0.00, @cust, @prod, @chan, @promo);
    PRINT 'PASS  P3: same-day dates, quantity 0 and price 0 accepted';
END TRY
BEGIN CATCH
    PRINT 'FAIL  P3: boundary values rejected -> ' + ERROR_MESSAGE();
END CATCH;

/* ---------------- Negative tests ---------------- */

-- N1: negative quantity (CK_SALES_QUANTITY)
BEGIN TRY
    INSERT INTO SALES_TRANSACTION (SALESTRANS_ID, SALE_DATE, SHIPPING_DATE, PAYMENT_DATE,
        QUANTITY_SOLD, UNIT_PRICE, CUST_ID, PROD_ID, CHANNEL_ID, PROMO_ID)
    VALUES (@id + 10, '2014-05-01', '2014-05-04', '2014-05-20', -1, 49.99, @cust, @prod, @chan, @promo);
    PRINT 'FAIL  N1: quantity -1 was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N1: quantity -1 rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N2: negative unit price (CK_SALES_UNIT_PRICE)
BEGIN TRY
    INSERT INTO SALES_TRANSACTION (SALESTRANS_ID, SALE_DATE, SHIPPING_DATE, PAYMENT_DATE,
        QUANTITY_SOLD, UNIT_PRICE, CUST_ID, PROD_ID, CHANNEL_ID, PROMO_ID)
    VALUES (@id + 11, '2014-05-01', '2014-05-04', '2014-05-20', 2, -0.01, @cust, @prod, @chan, @promo);
    PRINT 'FAIL  N2: unit price -0.01 was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N2: unit price -0.01 rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N3: shipped before the sale (CK_SALES_SHIP_DATE)
BEGIN TRY
    INSERT INTO SALES_TRANSACTION (SALESTRANS_ID, SALE_DATE, SHIPPING_DATE, PAYMENT_DATE,
        QUANTITY_SOLD, UNIT_PRICE, CUST_ID, PROD_ID, CHANNEL_ID, PROMO_ID)
    VALUES (@id + 12, '2014-05-10', '2014-05-09', '2014-05-20', 2, 49.99, @cust, @prod, @chan, @promo);
    PRINT 'FAIL  N3: shipping date before sale date was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N3: shipping date before sale date rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N4: paid before the sale (CK_SALES_PAY_DATE)
BEGIN TRY
    INSERT INTO SALES_TRANSACTION (SALESTRANS_ID, SALE_DATE, SHIPPING_DATE, PAYMENT_DATE,
        QUANTITY_SOLD, UNIT_PRICE, CUST_ID, PROD_ID, CHANNEL_ID, PROMO_ID)
    VALUES (@id + 13, '2014-05-10', '2014-05-12', '2014-05-01', 2, 49.99, @cust, @prod, @chan, @promo);
    PRINT 'FAIL  N4: payment date before sale date was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N4: payment date before sale date rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N5: NULL sale date (NOT NULL)
BEGIN TRY
    INSERT INTO SALES_TRANSACTION (SALESTRANS_ID, SALE_DATE, SHIPPING_DATE, PAYMENT_DATE,
        QUANTITY_SOLD, UNIT_PRICE, CUST_ID, PROD_ID, CHANNEL_ID, PROMO_ID)
    VALUES (@id + 14, NULL, NULL, NULL, 2, 49.99, @cust, @prod, @chan, @promo);
    PRINT 'FAIL  N5: NULL SALE_DATE was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N5: NULL SALE_DATE rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N6: customer that does not exist (FK_SALES_CUSTOMER)
BEGIN TRY
    INSERT INTO SALES_TRANSACTION (SALESTRANS_ID, SALE_DATE, SHIPPING_DATE, PAYMENT_DATE,
        QUANTITY_SOLD, UNIT_PRICE, CUST_ID, PROD_ID, CHANNEL_ID, PROMO_ID)
    VALUES (@id + 15, '2014-05-01', '2014-05-04', '2014-05-20', 2, 49.99, -1, @prod, @chan, @promo);
    PRINT 'FAIL  N6: unknown CUST_ID was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N6: unknown CUST_ID rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N7: product that does not exist (FK_SALES_PRODUCT)
BEGIN TRY
    INSERT INTO SALES_TRANSACTION (SALESTRANS_ID, SALE_DATE, SHIPPING_DATE, PAYMENT_DATE,
        QUANTITY_SOLD, UNIT_PRICE, CUST_ID, PROD_ID, CHANNEL_ID, PROMO_ID)
    VALUES (@id + 16, '2014-05-01', '2014-05-04', '2014-05-20', 2, 49.99, @cust, -1, @chan, @promo);
    PRINT 'FAIL  N7: unknown PROD_ID was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N7: unknown PROD_ID rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N8: channel that does not exist (FK_SALES_CHANNEL)
BEGIN TRY
    INSERT INTO SALES_TRANSACTION (SALESTRANS_ID, SALE_DATE, SHIPPING_DATE, PAYMENT_DATE,
        QUANTITY_SOLD, UNIT_PRICE, CUST_ID, PROD_ID, CHANNEL_ID, PROMO_ID)
    VALUES (@id + 17, '2014-05-01', '2014-05-04', '2014-05-20', 2, 49.99, @cust, @prod, -1, @promo);
    PRINT 'FAIL  N8: unknown CHANNEL_ID was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N8: unknown CHANNEL_ID rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N9: promotion that does not exist (FK_SALES_PROMOTION)
BEGIN TRY
    INSERT INTO SALES_TRANSACTION (SALESTRANS_ID, SALE_DATE, SHIPPING_DATE, PAYMENT_DATE,
        QUANTITY_SOLD, UNIT_PRICE, CUST_ID, PROD_ID, CHANNEL_ID, PROMO_ID)
    VALUES (@id + 18, '2014-05-01', '2014-05-04', '2014-05-20', 2, 49.99, @cust, @prod, @chan, -1);
    PRINT 'FAIL  N9: unknown PROMO_ID was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N9: unknown PROMO_ID rejected -> ' + ERROR_MESSAGE();
END CATCH;

-- N10: duplicate primary key (PK_SALES_TRANSACTION)
BEGIN TRY
    INSERT INTO SALES_TRANSACTION (SALESTRANS_ID, SALE_DATE, SHIPPING_DATE, PAYMENT_DATE,
        QUANTITY_SOLD, UNIT_PRICE, CUST_ID, PROD_ID, CHANNEL_ID, PROMO_ID)
    VALUES (@existing_id, '2014-05-01', '2014-05-04', '2014-05-20', 2, 49.99, @cust, @prod, @chan, @promo);
    PRINT 'FAIL  N10: duplicate SALESTRANS_ID was accepted';
END TRY
BEGIN CATCH
    PRINT 'PASS  N10: duplicate SALESTRANS_ID rejected -> ' + ERROR_MESSAGE();
END CATCH;

IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
PRINT '--- Rolled back ---';
