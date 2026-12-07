CREATE DATABASE IF NOT EXISTS ecommerce_db;
USE ecommerce_db;

CREATE TABLE products(
	Product_ID        VARCHAR(15) PRIMARY KEY,
    Product_Name      VARCHAR(60),
    Category          VARCHAR(30),
    Brand             VARCHAR(30),
    Original_Price    DECIMAL(12,2),
    Discount_Percent  TINYINT,
    Discount_Amount   DECIMAL(12,2),
    Selling_Price     DECIMAL(12,2),
    Stock_Quantity    INT,
    Weight_kg         DECIMAL(6,2),
    Avg_Rating        DECIMAL(3,2),
    Total_Reviews     INT
);
# -----------------------------------------------------------------------------------------------------
CREATE TABLE customers (
    Customer_ID        VARCHAR(15) PRIMARY KEY,
    Gender             VARCHAR(10),
    Age                TINYINT UNSIGNED,
    Age_Group          VARCHAR(10),
    Date_of_Birth      DATE,
    City               VARCHAR(30),
    State              VARCHAR(30),
    Pincode            VARCHAR(6),
    Registration_Date  DATE,
    Customer_Tier      VARCHAR(15)
);
#------------------------------------------------------------------------------------------------------
CREATE TABLE sales (
    Order_ID         VARCHAR(15) PRIMARY KEY,
    Customer_ID      VARCHAR(15),
    Product_ID       VARCHAR(15),
    Order_Date       DATE,
    Order_Time       TIME,
    Delivery_Date    DATE,
    Quantity         INT,
    Unit_Price       DECIMAL(12,2),
    Order_Value      DECIMAL(14,2),
    Shipping_Cost    DECIMAL(10,2),
    Coupon_Code      VARCHAR(15),     -- NULL = no coupon
    Coupon_Discount  DECIMAL(12,2),
    Total_Amount     DECIMAL(14,2),
    Payment_Mode     VARCHAR(20),
    Order_Status     VARCHAR(15),
    Rating           DECIMAL(2,1),    -- CSV stores 4.0, 5.0 etc.; NULL = no rating
    Review_Text      VARCHAR(100)     -- NULL = no review
);
# -----------------------------------------------------------------------------------------------------
LOAD DATA LOCAL INFILE 'path/to/products.csv'
INTO TABLE products
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;
# ------------------------------------------------------------------------------------------------------
LOAD DATA LOCAL INFILE 'path/to/customers.csv'
INTO TABLE customers
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(
    @Customer_ID,
    @skip1,
    @Gender,
    @Age,
    @Age_Group,
    @Date_of_Birth,
    @skip2,
    @skip3,
    @City,
    @State,
    @Pincode,
    @Registration_Date,
    @Customer_Tier,
    @skip4,
    @skip5
)
SET
    Customer_ID       = NULLIF(TRIM(@Customer_ID), ''),
    Gender            = NULLIF(TRIM(@Gender), ''),
    Age               = NULLIF(TRIM(@Age), ''),
    Age_Group         = NULLIF(TRIM(@Age_Group), ''),
    Date_of_Birth     = STR_TO_DATE(NULLIF(TRIM(@Date_of_Birth), ''), '%Y-%m-%d'),
    City              = NULLIF(TRIM(@City), ''),
    State             = NULLIF(TRIM(@State), ''),
    Pincode           = NULLIF(TRIM(@Pincode), ''),
    Registration_Date = STR_TO_DATE(NULLIF(TRIM(@Registration_Date), ''), '%Y-%m-%d'),
    Customer_Tier     = NULLIF(TRIM(@Customer_Tier), '');

UPDATE customers SET state = 'Uttar Pradesh' WHERE state = 'UP';
# -----------------------------------------------------------------------------------------------------
LOAD DATA LOCAL INFILE 'path/to/sales.csv'
INTO TABLE sales
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(Order_ID, Customer_ID, Product_ID, Order_Date, Order_Time, Delivery_Date,
 Quantity, Unit_Price, Order_Value, Shipping_Cost,
 @coupon, Coupon_Discount, Total_Amount, Payment_Mode, Order_Status,
 @rating, @review,
 @skip_city, @skip_state, @skip_age, @skip_age_group)
SET 
	Coupon_Code = NULLIF(@coupon, ''),
    Rating      = NULLIF(@rating, ''),
    Review_Text = NULLIF(@review, '');
# ------------------------------------------------------------------------------------------------------