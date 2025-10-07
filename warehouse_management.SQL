CREATE DATABASE WarehouseManagement;
GO
USE WarehouseManagement;
GO

CREATE TABLE Warehouses (
    WarehouseID INT IDENTITY(1,1) PRIMARY KEY,
    WarehouseName NVARCHAR(100) NOT NULL,
    Location NVARCHAR(100),
    Capacity INT NOT NULL
);

CREATE TABLE Suppliers (
    SupplierID INT IDENTITY(1,1) PRIMARY KEY,
    SupplierName NVARCHAR(100) NOT NULL,
    ContactName NVARCHAR(50),
    Phone NVARCHAR(20),
    Email NVARCHAR(100),
    City NVARCHAR(50)
);

CREATE TABLE Goods (
    GoodID INT IDENTITY(1,1) PRIMARY KEY,
    GoodName NVARCHAR(100) NOT NULL,
    WarehouseID INT,
    SupplierID INT,
    UnitPrice DECIMAL(10,2) NOT NULL,
    QuantityInStock INT DEFAULT 0,
    Description NVARCHAR(500),
    FOREIGN KEY (WarehouseID) REFERENCES Warehouses(WarehouseID),
    FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID)
);

CREATE TABLE Supplies (
    SupplyID INT IDENTITY(1,1) PRIMARY KEY,
    SupplierID INT NOT NULL,
    WarehouseID INT NOT NULL,
    SupplyDate DATETIME DEFAULT GETDATE(),
    TotalCost DECIMAL(10,2),
    Status NVARCHAR(20) DEFAULT 'Pending',
    FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID),
    FOREIGN KEY (WarehouseID) REFERENCES Warehouses(WarehouseID)
);

CREATE TABLE Movements (
    MovementID INT IDENTITY(1,1) PRIMARY KEY,
    GoodID INT NOT NULL,
    FromWarehouseID INT NOT NULL,
    ToWarehouseID INT NOT NULL,
    Quantity INT NOT NULL,
    MovementDate DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (GoodID) REFERENCES Goods(GoodID),
    FOREIGN KEY (FromWarehouseID) REFERENCES Warehouses(WarehouseID),
    FOREIGN KEY (ToWarehouseID) REFERENCES Warehouses(WarehouseID)
);

INSERT INTO Warehouses (WarehouseName, Location, Capacity) VALUES
('Главный склад', 'Москва', 15000),
('Региональный склад', 'Казань', 8000),
('Западный склад', 'Калининград', 4000);

INSERT INTO Suppliers (SupplierName, ContactName, Phone, Email, City) VALUES
('TechDist', 'Олег Иванов', '+7-495-222-3333', 'oleg@techdist.ru', 'Москва'),
('GlobalParts', 'Анна Кузнецова', '+7-843-444-5555', 'anna@globalparts.ru', 'Казань'),
('WestSupply', 'Виктор Соколов', '+7-401-666-7777', 'victor@westsupply.ru', 'Калининград'),
('StockPro', 'Елена Морозова', '+7-495-888-9999', 'elena@stockpro.ru', 'Москва');

INSERT INTO Goods (GoodName, WarehouseID, SupplierID, UnitPrice, QuantityInStock, Description) VALUES
('Процессор Intel', 1, 1, 25000.00, 60, 'Процессор для ПК'),
('Видеокарта NVIDIA', 2, 2, 35000.00, 40, 'Графический адаптер'),
('SSD Kingston', 1, 3, 6000.00, 100, 'Твердотельный накопитель'),
('Оперативная память Corsair', 3, 4, 8000.00, 80, '16 ГБ DDR4'),
('Блок питания ASUS', 2, 1, 5000.00, 120, 'Блок питания 600W'),
('Материнская плата MSI', 1, 2, 12000.00, 50, 'Материнская плата ATX'),
('Кулер Noctua', 3, 3, 4000.00, 70, 'Система охлаждения');

INSERT INTO Supplies (SupplierID, WarehouseID, SupplyDate, TotalCost, Status) VALUES
(1, 1, '2024-02-01', 1500000.00, 'Completed'),
(2, 2, '2024-02-03', 1400000.00, 'Completed'),
(3, 1, '2024-02-05', 600000.00, 'Pending'),
(4, 3, '2024-02-07', 640000.00, 'Processing'),
(1, 2, '2024-02-09', 600000.00, 'Completed');

INSERT INTO Movements (GoodID, FromWarehouseID, ToWarehouseID, Quantity, MovementDate) VALUES
(1, 1, 2, 15, '2024-02-02'),
(2, 2, 3, 10, '2024-02-04'),
(3, 1, 3, 20, '2024-02-06'),
(4, 3, 1, 25, '2024-02-08'),
(5, 2, 1, 30, '2024-02-10');

-- 1.1
SELECT g.GoodName, w.WarehouseName, g.QuantityInStock, g.UnitPrice * g.QuantityInStock AS StockValue
FROM Goods g
INNER JOIN Warehouses w ON g.WarehouseID = w.WarehouseID;

-- 1.2
SELECT s.SupplyID, sup.SupplierName, sup.City, s.TotalCost, s.Status
FROM Supplies s
INNER JOIN Suppliers sup ON s.SupplierID = sup.SupplierID;

-- 1.3
SELECT m.MovementID, g.GoodName, m.Quantity, m.MovementDate
FROM Movements m
INNER JOIN Goods g ON m.GoodID = g.GoodID;

-- 2.1
SELECT w.WarehouseName, w.Capacity, SUM(g.QuantityInStock) AS OccupiedSpace
FROM Warehouses w
LEFT JOIN Goods g ON w.WarehouseID = g.WarehouseID
GROUP BY w.WarehouseID, w.WarehouseName, w.Capacity;

-- 2.2
SELECT sup.SupplierName, COUNT(g.GoodID) AS GoodsCount, SUM(g.QuantityInStock) AS TotalStock
FROM Suppliers sup
LEFT JOIN Goods g ON sup.SupplierID = g.SupplierID
GROUP BY sup.SupplierID, sup.SupplierName;

-- 3.1
SELECT g.GoodName, s.SupplyID, s.SupplyDate, s.TotalCost
FROM Supplies s
RIGHT JOIN Goods g ON s.SupplierID = g.SupplierID
ORDER BY g.GoodName;

-- 4.1
SELECT COALESCE(w.Location, sup.City) AS Location,
       COUNT(DISTINCT w.WarehouseID) AS WarehousesCount,
       COUNT(DISTINCT sup.SupplierID) AS SuppliersCount,
       SUM(g.QuantityInStock) AS TotalGoods
FROM Warehouses w
FULL OUTER JOIN Suppliers sup ON w.Location = sup.City
LEFT JOIN Goods g ON w.WarehouseID = g.WarehouseID
GROUP BY COALESCE(w.Location, sup.City);

-- 5.1
SELECT 
    s.SupplyID,
    sup.SupplierName,
    w.WarehouseName,
    g.GoodName,
    s.TotalCost,
    s.SupplyDate,
    s.Status
FROM Supplies s
INNER JOIN Suppliers sup ON s.SupplierID = sup.SupplierID
INNER JOIN Warehouses w ON s.WarehouseID = w.WarehouseID
INNER JOIN Goods g ON g.SupplierID = s.SupplierID AND g.WarehouseID = s.WarehouseID
ORDER BY s.SupplyDate;

-- 5.2
SELECT TOP 3
    w.WarehouseName,
    COUNT(m.MovementID) AS MovementCount,
    SUM(m.Quantity) AS TotalMoved
FROM Warehouses w
INNER JOIN Movements m ON w.WarehouseID = m.ToWarehouseID
INNER JOIN Goods g ON m.GoodID = g.GoodID
GROUP BY w.WarehouseID, w.WarehouseName
ORDER BY TotalMoved DESC;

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
    SUM(g.QuantityInStock) AS TotalStock,
    COUNT(DISTINCT m.MovementID) AS MovementsIn,
    SUM(m.Quantity) AS TotalMovedIn
FROM Warehouses w
LEFT JOIN Goods g ON w.WarehouseID = g.WarehouseID
LEFT JOIN Movements m ON w.WarehouseID = m.ToWarehouseID
GROUP BY w.WarehouseID, w.WarehouseName, w.Capacity
ORDER BY TotalStock DESC;

-- 7.2
SELECT 
    sup.SupplierName,
    COUNT(g.GoodID) AS GoodsCount,
    AVG(g.UnitPrice) AS AvgUnitPrice,
    SUM(g.QuantityInStock * g.UnitPrice) AS TotalStockValue
FROM Suppliers sup
LEFT JOIN Goods g ON sup.SupplierID = g.SupplierID
GROUP BY sup.SupplierID, sup.SupplierName
ORDER BY TotalStockValue DESC;