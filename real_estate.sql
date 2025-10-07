CREATE DATABASE RealEstate;
GO
USE RealEstate;
GO

CREATE TABLE Districts (
    DistrictID INT IDENTITY(1,1) PRIMARY KEY,
    DistrictName NVARCHAR(100) NOT NULL,
    City NVARCHAR(50)
);

CREATE TABLE Clients (
    ClientID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Phone NVARCHAR(20),
    Email NVARCHAR(100)
);

CREATE TABLE Agents (
    AgentID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Phone NVARCHAR(20),
    HireDate DATETIME DEFAULT GETDATE()
);

CREATE TABLE Properties (
    PropertyID INT IDENTITY(1,1) PRIMARY KEY,
    DistrictID INT NOT NULL,
    Address NVARCHAR(200) NOT NULL,
    Price DECIMAL(15,2) NOT NULL,
    Area INT NOT NULL,
    Description NVARCHAR(500),
    FOREIGN KEY (DistrictID) REFERENCES Districts(DistrictID)
);

CREATE TABLE Deals (
    DealID INT IDENTITY(1,1) PRIMARY KEY,
    ClientID INT NOT NULL,
    AgentID INT NOT NULL,
    PropertyID INT NOT NULL,
    DealDate DATETIME DEFAULT GETDATE(),
    DealAmount DECIMAL(15,2),
    FOREIGN KEY (ClientID) REFERENCES Clients(ClientID),
    FOREIGN KEY (AgentID) REFERENCES Agents(AgentID),
    FOREIGN KEY (PropertyID) REFERENCES Properties(PropertyID)
);

INSERT INTO Districts (DistrictName, City) VALUES
('Центр', 'Москва'),
('Южный', 'Москва'),
('Ленинский', 'Санкт-Петербург'),
('Пригород', 'Казань');

INSERT INTO Clients (FullName, Phone, Email) VALUES
('Иван Смирнов', '+7-915-123-4567', 'ivan@email.com'),
('Елена Попова', '+7-921-987-6543', 'elena@email.com'),
('Андрей Козлов', '+7-916-555-0123', 'andrey@email.com'),
('Ольга Сидорова', '+7-495-777-8888', 'olga@email.com');

INSERT INTO Agents (FullName, Phone) VALUES
('Петр Иванов', '+7-495-222-3333'),
('Анна Кузнецова', '+7-812-444-5555'),
('Сергей Морозов', '+7-843-666-7777'),
('Мария Васильева', '+7-495-888-9999');

INSERT INTO Properties (DistrictID, Address, Price, Area, Description) VALUES
(1, 'ул. Тверская, 10', 15000000.00, 80, 'Квартира в центре'),
(2, 'ул. Южная, 5', 8000000.00, 60, 'Квартира с видом на парк'),
(3, 'пр. Ленина, 15', 10000000.00, 70, 'Квартира в историческом районе'),
(4, 'ул. Заречная, 20', 5000000.00, 50, 'Квартира в пригороде'),
(1, 'ул. Арбат, 25', 20000000.00, 100, 'Элитная квартира');

INSERT INTO Deals (ClientID, AgentID, PropertyID, DealDate, DealAmount) VALUES
(1, 1, 1, '2024-05-01', 15000000.00),
(2, 2, 2, '2024-05-02', 8000000.00),
(3, 3, 3, '2024-05-03', 10000000.00),
(4, 1, 4, '2024-05-04', 5000000.00),
(2, 4, 5, '2024-05-05', 20000000.00);

-- 1.1
SELECT p.Address, d.DistrictName, p.Price, p.Area
FROM Properties p
INNER JOIN Districts d ON p.DistrictID = d.DistrictID;

-- 1.2
SELECT d.DealID, c.FullName AS ClientName, a.FullName AS AgentName
FROM Deals d
INNER JOIN Clients c ON d.ClientID = c.ClientID
INNER JOIN Agents a ON d.AgentID = a.AgentID;

-- 1.3
SELECT d.DealID, p.Address, d.DealAmount, d.DealDate
FROM Deals d
INNER JOIN Properties p ON d.PropertyID = p.PropertyID;

-- 2.1
SELECT d.DistrictName, COUNT(p.PropertyID) AS PropertyCount
FROM Districts d
LEFT JOIN Properties p ON d.DistrictID = p.DistrictID
GROUP BY d.DistrictID, d.DistrictName;

-- 2.2
SELECT a.FullName, COUNT(d.DealID) AS DealCount
FROM Agents a
LEFT JOIN Deals d ON a.AgentID = d.AgentID
GROUP BY a.AgentID, a.FullName;

-- 3.1
SELECT p.Address, d.DealID, d.DealAmount, d.DealDate
FROM Deals d
RIGHT JOIN Properties p ON d.PropertyID = p.PropertyID
ORDER BY p.Address;

-- 4.1
SELECT COALESCE(d.City, c.City) AS City,
       COUNT(DISTINCT p.PropertyID) AS PropertyCount,
       COUNT(DISTINCT de.DealID) AS DealCount
FROM Districts d
FULL OUTER JOIN Properties p ON d.DistrictID = p.DistrictID
FULL OUTER JOIN Deals de ON p.PropertyID = de.PropertyID
LEFT JOIN Clients c ON de.ClientID = c.ClientID
GROUP BY COALESCE(d.City, c.City);

-- 5.1
SELECT 
    d.DealID,
    c.FullName AS ClientName,
    a.FullName AS AgentName,
    p.Address,
    di.DistrictName,
    d.DealAmount,
    d.DealDate
FROM Deals d
INNER JOIN Clients c ON d.ClientID = c.ClientID
INNER JOIN Agents a ON d.AgentID = a.AgentID
INNER JOIN Properties p ON d.PropertyID = p.PropertyID
INNER JOIN Districts di ON p.DistrictID = di.DistrictID
ORDER BY d.DealDate;

-- 5.2
SELECT TOP 3
    a.FullName,
    COUNT(d.DealID) AS DealCount,
    SUM(d.DealAmount) AS TotalRevenue
FROM Agents a
INNER JOIN Deals d ON a.AgentID = d.AgentID
INNER JOIN Properties p ON d.PropertyID = p.PropertyID
GROUP BY a.AgentID, a.FullName
ORDER BY TotalRevenue DESC;

-- 6.1
SELECT 
    p1.Address AS Property1,
    p2.Address AS Property2,
    d.DistrictName
FROM Properties p1
INNER JOIN Properties p2 ON p1.DistrictID = p2.DistrictID AND p1.PropertyID < p2.PropertyID
INNER JOIN Districts d ON p1.DistrictID = d.DistrictID
ORDER BY d.DistrictName;

-- 7.1
SELECT 
    d.DistrictName,
    COUNT(p.PropertyID) AS PropertyCount,
    AVG(p.Price) AS AvgPrice,
    SUM(de.DealAmount) AS TotalDeals
FROM Districts d
LEFT JOIN Properties p ON d.DistrictID = p.DistrictID
LEFT JOIN Deals de ON p.PropertyID = de.PropertyID
GROUP BY d.DistrictID, d.DistrictName
ORDER BY TotalDeals DESC;

-- 7.2
SELECT 
    YEAR(d.DealDate) AS DealYear,
    MONTH(d.DealDate) AS DealMonth,
    COUNT(d.DealID) AS DealCount,
    SUM(d.DealAmount) AS TotalRevenue
FROM Deals d
INNER JOIN Properties p ON d.PropertyID = p.PropertyID
GROUP BY YEAR(d.DealDate), MONTH(d.DealDate)
ORDER BY DealYear, DealMonth;