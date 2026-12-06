/* ---------------------------------------------------------------------
   U01 - Sales Manager: read-only
   --------------------------------------------------------------------- */
GRANT SELECT ON dbo.BV01_MultiChannel_Customers          TO U01;  -- BQ01
GRANT SELECT ON dbo.BV02_Sales_By_Region_Category        TO U01;  -- BQ02 (indexed view)
GRANT SELECT ON dbo.BV09_Sales_With_Channel              TO U01;  -- BQ11
GRANT SELECT ON dbo.BV15_Actual_Discount_Discount_Rate   TO U01;  -- BQ17

/* ---------------------------------------------------------------------
   U02 - Accountant / Finance: read + record payments
   --------------------------------------------------------------------- */
GRANT SELECT ON dbo.BV03_Customer_Late_Payment_Status    TO U02;  -- BQ03
GRANT SELECT ON dbo.BV04_Record_Payment                  TO U02;  -- BQ04
GRANT UPDATE (PAYMENT_DATE) ON dbo.BV04_Record_Payment   TO U02;  -- BQ04: record a payment
GRANT SELECT ON dbo.BV13_Revenue_By_ChannelClass_Month   TO U02;  -- BQ15
GRANT SELECT ON dbo.BV15_Actual_Discount_Discount_Rate   TO U02;  -- BQ17

/* ---------------------------------------------------------------------
   U03 - Marketing Manager: read + extend promotions through SP01
   --------------------------------------------------------------------- */
GRANT SELECT  ON dbo.BV05_Promotion_Sales                TO U03;  -- BQ05
GRANT EXECUTE ON dbo.SP01_Extend_Promotion               TO U03;  -- BQ06
GRANT SELECT  ON dbo.BV14_Promotion_Performance_Cost     TO U03;  -- BQ16

/* ---------------------------------------------------------------------
   U04 - Inventory / Product Manager: read + delete unsold products through SP02
   --------------------------------------------------------------------- */
GRANT SELECT  ON dbo.BV06_Products_Stopped_Selling        TO U04;  -- BQ07
GRANT EXECUTE ON dbo.SP02_Delete_Unsold_Products          TO U04;  -- BQ08
GRANT SELECT  ON dbo.BV11_Units_By_Category_Subregion_IDX TO U04;  -- BQ13 (indexed view)
GRANT SELECT  ON dbo.BV12_Qty_Extremes_Category_Region    TO U04;  -- BQ14

/* ---------------------------------------------------------------------
   U05 - Executive / Senior Manager: read-only
   --------------------------------------------------------------------- */
GRANT SELECT ON dbo.BV07_Monthly_Revenue_Region_Channel  TO U05;  -- BQ09 (indexed view)
GRANT SELECT ON dbo.BV08_HighValue_Slow_Shipments        TO U05;  -- BQ10
GRANT SELECT ON dbo.BV10_Channels_HighValue_Q4           TO U05;  -- BQ12
GO


/* =====================================================================
   Check: list every permission held by U01-U05
   ===================================================================== */
SELECT
    pr.name                         AS USER_NAME,
    o.name                          AS OBJECT_NAME,
    pe.permission_name              AS PERMISSION,
    COL_NAME(pe.major_id, pe.minor_id) AS COLUMN_NAME   -- filled only for column-level grants
FROM sys.database_permissions AS pe
JOIN sys.database_principals  AS pr ON pr.principal_id = pe.grantee_principal_id
JOIN sys.objects              AS o  ON o.object_id     = pe.major_id
WHERE pr.name IN ('U01', 'U02', 'U03', 'U04', 'U05')
ORDER BY pr.name, o.name, pe.permission_name;
