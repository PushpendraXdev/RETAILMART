-- ============================================================
-- RETAILMART DATA WAREHOUSE
-- TASK 2: DIM_PRODUCT - SCD TYPE 2 LOAD
-- Original Task 2 SQL
-- ============================================================

-- First, load original product versions.
-- Products with updates will have their old version closed
-- on the day before EFFECTIVEDATE.

INSERT INTO DIM_PRODUCT (
    PRODUCT_ID,
    PRODUCT_NAME,
    CATEGORY,
    BRAND,
    UNIT_PRICE,
    UNIT_COST,
    EFFECTIVE_FROM,
    EFFECTIVE_TO,
    IS_CURRENT
)
WITH UPDATES AS (
    SELECT
        PRODUCTID,
        MIN(
            CASE
                WHEN VALIDATE_CONVERSION(
                    TRIM(EFFECTIVEDATE) AS DATE, 'YYYY-MM-DD'
                ) = 1
                THEN TO_DATE(TRIM(EFFECTIVEDATE), 'YYYY-MM-DD')
            END
        ) AS UPDATE_DATE
    FROM RAW_PRODUCT_UPDATES
    GROUP BY PRODUCTID
)
SELECT
    p.PRODUCTID,
    p.PRODUCTNAME,
    p.CATEGORY,
    p.BRAND,
    TO_NUMBER(p.UNITPRICE),
    TO_NUMBER(p.UNITCOST),
    DATE '2026-10-01',
    NVL(u.UPDATE_DATE - 1, DATE '9999-12-31'),
    CASE
        WHEN u.UPDATE_DATE IS NULL THEN 'Y'
        ELSE 'N'
    END
FROM RAW_PRODUCTS p
LEFT JOIN UPDATES u
    ON p.PRODUCTID = u.PRODUCTID;

-- Now load updated product versions.
INSERT INTO DIM_PRODUCT (
    PRODUCT_ID,
    PRODUCT_NAME,
    CATEGORY,
    BRAND,
    UNIT_PRICE,
    UNIT_COST,
    EFFECTIVE_FROM,
    EFFECTIVE_TO,
    IS_CURRENT
)
SELECT
    PRODUCTID,
    PRODUCTNAME,
    CATEGORY,
    BRAND,
    TO_NUMBER(UNITPRICE),
    TO_NUMBER(UNITCOST),
    TO_DATE(TRIM(EFFECTIVEDATE), 'YYYY-MM-DD'),
    DATE '9999-12-31',
    'Y'
FROM RAW_PRODUCT_UPDATES
WHERE VALIDATE_CONVERSION(
    TRIM(EFFECTIVEDATE) AS DATE, 'YYYY-MM-DD'
) = 1;

COMMIT;
