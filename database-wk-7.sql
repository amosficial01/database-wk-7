Question 1: Achieving 1NF (First Normal Form)
To transform the ProductDetail table into 1NF, each cell must contain only a single, atomic value. 
The original table violates this by having multiple products in the Products column. The SQL query 
below de-normalizes the data by splitting the Products column's values into individual rows.


WITH ProductDetail(OrderID, CustomerName, Products) AS (
    SELECT 101, 'John Doe', 'Laptop, Mouse'
    UNION ALL SELECT 102, 'Jane Smith', 'Tablet, Keyboard, Mouse'
    UNION ALL SELECT 103, 'Emily Clark', 'Phone'
),
Tally(n) AS (
    SELECT 1
    UNION ALL SELECT n + 1 FROM Tally WHERE n < 10
)
SELECT
    OrderID,
    CustomerName,
    TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(Products, ',', Tally.n), ',', -1)) AS Product
FROM ProductDetail
JOIN Tally ON Tally.n <= LENGTH(Products) - LENGTH(REPLACE(Products, ',', '')) + 1
ORDER BY OrderID, Product;

Question 2: Achieving 2NF (Second Normal Form)

The OrderDetails table is in 1NF, but it has a partial dependency, which violates 2NF. The CustomerName column depends on only part
 of the composite primary key (OrderID), not the full key (OrderID and Product). To resolve this, we split the table into two: Orders
(for OrderID and CustomerName) and OrderItems (for OrderID, Product, and Quantity), ensuring all non-key attributes fully depend on the entire primary key.

-- Create the new Orders and OrderItems tables
CREATE TABLE Orders (
  OrderID INT PRIMARY KEY,
  CustomerName VARCHAR(255)
);

CREATE TABLE OrderItems (
  OrderID INT,
  Product VARCHAR(255),
  Quantity INT,
  PRIMARY KEY (OrderID, Product),
  FOREIGN KEY (OrderID) REFERENCES Orders(OrderID)
);

-- Insert data into the new tables
INSERT INTO Orders (OrderID, CustomerName)
VALUES
  (101, 'John Doe'),
  (102, 'Jane Smith'),
  (103, 'Emily Clark');

INSERT INTO OrderItems (OrderID, Product, Quantity)
VALUES
  (101, 'Laptop', 2),
  (101, 'Mouse', 1),
  (102, 'Tablet', 3),
  (102, 'Keyboard', 1),
  (102, 'Mouse', 2),
  (103, 'Phone', 1);

-- Select to show the new tables
SELECT * FROM Orders;
SELECT * FROM OrderItems;