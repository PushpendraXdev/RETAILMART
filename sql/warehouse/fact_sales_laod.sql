-- ============================================================
-- RETAILMART DATA WAREHOUSE
-- TASK 2: FACT_SALES LOAD
-- Original Task 2 SQL
-- Only VALID staging records are loaded.
-- Product version is selected according to BILLDATE.
-- ============================================================

INSERT INTO FACT_SALES (
    BILL_ID,
    DATE_KEY,
    CUSTOMER_SK,
    PRODUCT_SK,
    STORE_SK,
    QTY,
    UNIT_PRICE,
    DISCOUNT,
    GROSS_AMOUNT,
    DISCOUNT_AMOUNT,
    NET_AMOUNT,
    SOURCE_FILE
)
SELECT
    s.BILLID,
    TO_NUMBER(TO_CHAR(s.BILLDATE, 'YYYYMMDD')),
    c.CUSTOMER_SK,
    p.PRODUCT_SK,
    st.STORE_SK,
    s.QTY,
    s.UNITPRICE,
    s.DISCOUNT,
    ROUND(s.QTY * s.UNITPRICE, 2),
    ROUND(s.QTY * s.UNITPRICE * s.DISCOUNT, 2),
    ROUND(
        s.QTY * s.UNITPRICE * (1 - s.DISCOUNT),
        2
    ),
    s.SOURCE_FILE
FROM STG_SALES s
JOIN DIM_CUSTOMER c
    ON s.CUSTOMERID = c.CUSTOMER_ID
JOIN DIM_STORE st
    ON s.STOREID = st.STORE_ID
JOIN DIM_PRODUCT p
    ON s.PRODUCTID = p.PRODUCT_ID
   AND s.BILLDATE >= p.EFFECTIVE_FROM
   AND s.BILLDATE <= p.EFFECTIVE_TO
WHERE s.VALIDATION_STATUS = 'VALID';

COMMIT;
