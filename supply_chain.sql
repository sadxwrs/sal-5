CREATE DATABASE SupplyChain;
GO
USE SupplyChain;
GO

CREATE TABLE Suppliers (
    SupplierID INT IDENTITY(1,1) PRIMARY KEY,
    SupplierName NVARCHAR(100) NOT NULL,
    ContactName NVARCHAR(50),
    Phone NVARCHAR(20),
    City NVARCHAR(50)
);

CREATE TABLE Warehouses (
    WarehouseID INT IDENTITY(1,1) PRIMARY KEY,
    WarehouseName NVARCHAR(100) NOT NULL,
    Location NVARCHAR(100),
    Capacity INT NOT NULL
);

CREATE TABLE Goods (
    GoodID INT IDENTITY(1,1) PRIMARY KEY,
    GoodName NVARCHAR(100) NOT NULL,
    SupplierID INT NOT NULL,
    WarehouseID INT NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL,
    StockQuantity INT DEFAULT 0,
    FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID),
    FOREIGN KEY (WarehouseID) REFERENCES Warehouses(WarehouseID)
);

CREATE TABLE Orders (
    OrderID INT IDENTITY(1,1) PRIMARY KEY,
    SupplierID INT NOT NULL,
    WarehouseID INT NOT NULL,
    OrderDate DATETIME DEFAULT GETDATE(),
    TotalCost DECIMAL(10,2),
    Status NVARCHAR(20) DEFAULT 'Pending',
    FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID),
    FOREIGN KEY (WarehouseID) REFERENCES Warehouses(WarehouseID)
);

CREATE TABLE Logistics (
    LogisticsID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL,
    GoodID INT NOT NULL,
    Quantity INT NOT NULL,
    DeliveryDate DATETIME DEFAULT GETDATE(),
    TransportCompany NVARCHAR(100),
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (GoodID) REFERENCES Goods(GoodID)
);

INSERT INTO Suppliers (SupplierName, ContactName, Phone, City) VALUES
('TechCorp', 'Иван Петров', '+7-495-123-4567', 'Москва'),
('GlobalGoods', 'Анна Сидорова', '+7-812-987-6543', 'Санкт-Петербург'),
('TradePro', 'Сергей Козлов', '+7-495-555-0123', 'Москва'),
('SupplyNet', 'Елена Морозова', '+7-495-777-8888', 'Казань');

INSERT INTO Warehouses (WarehouseName, Location, Capacity) VALUES
('Центральный склад', 'Москва', 20000),
('Северный склад', 'Санкт-Петербург', 10000),
('Восточный склад', 'Казань', 8000);

INSERT INTO Goods (GoodName, SupplierID, WarehouseID, UnitPrice, StockQuantity) VALUES
('Микрочип', 1, 1, 500.00, 1000),
('Батарея', 2, 2, 200.00, 500),
('Кабель USB', 3, 1, 50.00, 2000),
('Процессор', 4, 3, 1500.00, 300),
('Память RAM', 1, 2, 300.00, 800);

INSERT INTO Orders (SupplierID, WarehouseID, OrderDate, TotalCost, Status) VALUES
(1, 1, '2024-06-01', 500000.00, 'Completed'),
(2, 2, '2024-06-02', 100000.00, 'Completed'),
(3, 1, '2024-06-03', 100000.00, 'Pending'),
(4, 3, '2024-06-04', 450000.00, 'Processing'),
(1, 2, '2024-06-05', 240000.00, 'Completed');

INSERT INTO Logistics (OrderID, GoodID, Quantity, DeliveryDate, TransportCompany) VALUES
(1, 1, 200, '2024-06-02', 'FastTrans'),
(2, 2, 100, '2024-06-03', 'LogiStar'),
(3, 3, 500, '2024-06-04', 'TransCo'),
(4, 4, 50, '2024-06-05', 'FastTrans'),
(5, 5, 300, '2024-06-06', 'LogiStar');

-- 1.1
SELECT g.GoodName, w.WarehouseName, g.StockQuantity, g.UnitPrice * g.StockQuantity AS StockValue
FROM Goods g
INNER JOIN Warehouses w ON g.WarehouseID = w.WarehouseID;

-- 1.2
SELECT o.OrderID, s.SupplierName, o.TotalCost, o.Status
FROM Orders o
INNER JOIN Suppliers s ON o.SupplierID = s.SupplierID;

-- 1.3
SELECT l.LogisticsID, g.GoodName, l.Quantity, l.DeliveryDate, l.TransportCompany
FROM Logistics l
INNER JOIN Goods g ON l.GoodID = g.GoodID;

-- 2.1
SELECT w.WarehouseName, w.Capacity, SUM(g.StockQuantity) AS TotalStock
FROM Warehouses w
LEFT JOIN Goods g ON w.WarehouseID = g.WarehouseID
GROUP BY w.WarehouseID, w.WarehouseName, w.Capacity;

-- 2.2
SELECT s.SupplierName, COUNT(o.OrderID) AS OrderCount
FROM Suppliers s
LEFT JOIN Orders o ON s.SupplierID = o.SupplierID
GROUP BY s.SupplierID, s.SupplierName;

-- 3.1
SELECT g.GoodName, l.LogisticsID, l.Quantity, l.DeliveryDate
FROM Logistics l
RIGHT JOIN Goods g ON l.GoodID = g.GoodID
ORDER BY g.GoodName;

-- 4.1
SELECT COALESCE(s.City, w.Location) AS Location,
       COUNT(DISTINCT s.SupplierID) AS SupplierCount,
       COUNT(DISTINCT w.WarehouseID) AS WarehouseCount
FROM Suppliers s
FULL OUTER JOIN Warehouses w ON s.City = w.Location
GROUP BY COALESCE(s.City, w.Location);

-- 5.1
SELECT 
    l.LogisticsID,
    g.GoodName,
    s.SupplierName,
    w.WarehouseName,
    l.Quantity,
    l.DeliveryDate,
    l.TransportCompany
FROM Logistics l
INNER JOIN Goods g ON l.GoodID = g.GoodID
INNER JOIN Orders o ON l.OrderID = o.OrderID
INNER JOIN Suppliers s ON o.SupplierID = s.SupplierID
INNER JOIN Warehouses w ON o.WarehouseID = w.WarehouseID
ORDER BY l.DeliveryDate;

-- 5.2
SELECT TOP 3
    s.SupplierName,
    COUNT(l.LogisticsID) AS DeliveryCount,
    SUM(l.Quantity) AS TotalDelivered
FROM Suppliers s
INNER JOIN Goods g ON s.SupplierID = g.SupplierID
INNER JOIN Logistics l ON g.GoodID = l.GoodID
GROUP BY s.SupplierID, s.SupplierName
ORDER BY TotalDelivered DESC;

-- 6.1
SELECT 
    g1.GoodName AS Good1,
    g2.GoodName AS Good2,
    w.WarehouseName
FROM Goods g1
INNER JOIN Goods g2 ON g1.WarehouseID = g2.WarehouseID AND g1.GoodID < g2.GoodID
INNER JOIN Warehouses w ON g1.WarehouseID = w.WarehouseID
ORDER BY w.WarehouseName;

-- 7.1
SELECT 
    w.WarehouseName,
    w.Capacity,
    SUM(g.StockQuantity) AS TotalStock,
    COUNT(l.LogisticsID) AS DeliveryCount
FROM Warehouses w
LEFT JOIN Goods g ON w.WarehouseID = g.WarehouseID
LEFT JOIN Logistics l ON g.GoodID = l.GoodID
GROUP BY w.WarehouseID, w.WarehouseName, w.Capacity
ORDER BY TotalStock DESC;

-- 7.2
SELECT 
    YEAR(l.DeliveryDate) AS DeliveryYear,
    MONTH(l.DeliveryDate) AS DeliveryMonth,
    COUNT(l.LogisticsID) AS DeliveryCount,
    SUM(l.Quantity) AS TotalQuantity
FROM Logistics l
INNER JOIN Goods g ON l.GoodID = g.GoodID
GROUP BY YEAR(l.DeliveryDate), MONTH(l.DeliveryDate)
ORDER BY DeliveryYear, DeliveryMonth;