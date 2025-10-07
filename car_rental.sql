CREATE DATABASE CarRental;
GO
USE CarRental;
GO

CREATE TABLE Offices (
    OfficeID INT IDENTITY(1,1) PRIMARY KEY,
    OfficeName NVARCHAR(100) NOT NULL,
    City NVARCHAR(50),
    Address NVARCHAR(200)
);

CREATE TABLE Clients (
    ClientID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Phone NVARCHAR(20),
    Email NVARCHAR(100)
);

CREATE TABLE Cars (
    CarID INT IDENTITY(1,1) PRIMARY KEY,
    OfficeID INT NOT NULL,
    Model NVARCHAR(100) NOT NULL,
    DailyRate DECIMAL(10,2) NOT NULL,
    Status NVARCHAR(20) DEFAULT 'Available',
    FOREIGN KEY (OfficeID) REFERENCES Offices(OfficeID)
);

CREATE TABLE Rentals (
    RentalID INT IDENTITY(1,1) PRIMARY KEY,
    ClientID INT NOT NULL,
    CarID INT NOT NULL,
    OfficeID INT NOT NULL,
    RentalStartDate DATETIME DEFAULT GETDATE(),
    RentalEndDate DATETIME,
    TotalCost DECIMAL(10,2),
    FOREIGN KEY (ClientID) REFERENCES Clients(ClientID),
    FOREIGN KEY (CarID) REFERENCES Cars(CarID),
    FOREIGN KEY (OfficeID) REFERENCES Offices(OfficeID)
);

CREATE TABLE Insurances (
    InsuranceID INT IDENTITY(1,1) PRIMARY KEY,
    RentalID INT NOT NULL,
    InsuranceType NVARCHAR(50) NOT NULL,
    Cost DECIMAL(10,2),
    StartDate DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (RentalID) REFERENCES Rentals(RentalID)
);

INSERT INTO Offices (OfficeName, City, Address) VALUES
('Центральный офис', 'Москва', 'ул. Ленина, 10'),
('Северный офис', 'Санкт-Петербург', 'пр. Невский, 20'),
('Восточный офис', 'Казань', 'ул. Баумана, 15');

INSERT INTO Clients (FullName, Phone, Email) VALUES
('Иван Смирнов', '+7-915-123-4567', 'ivan@email.com'),
('Анна Попова', '+7-921-987-6543', 'anna@email.com'),
('Сергей Козлов', '+7-916-555-0123', 'sergey@email.com'),
('Елена Сидорова', '+7-495-777-8888', 'elena@email.com');

INSERT INTO Cars (OfficeID, Model, DailyRate, Status) VALUES
(1, 'Toyota Camry', 3000.00, 'Available'),
(2, 'BMW X5', 5000.00, 'Rented'),
(3, 'Hyundai Solaris', 2000.00, 'Available'),
(1, 'Mercedes E-Class', 4500.00, 'Rented'),
(2, 'Kia Rio', 2500.00, 'Available');

INSERT INTO Rentals (ClientID, CarID, OfficeID, RentalStartDate, RentalEndDate, TotalCost) VALUES
(1, 1, 1, '2024-07-01', '2024-07-03', 6000.00),
(2, 2, 2, '2024-07-02', '2024-07-05', 15000.00),
(3, 3, 3, '2024-07-03', '2024-07-04', 2000.00),
(4, 4, 1, '2024-07-04', '2024-07-06', 9000.00),
(2, 5, 2, '2024-07-05', '2024-07-07', 5000.00);

INSERT INTO Insurances (RentalID, InsuranceType, Cost, StartDate) VALUES
(1, 'Full Coverage', 500.00, '2024-07-01'),
(2, 'Basic Coverage', 300.00, '2024-07-02'),
(3, 'Full Coverage', 400.00, '2024-07-03'),
(4, 'Basic Coverage', 200.00, '2024-07-04'),
(5, 'Full Coverage', 600.00, '2024-07-05');

-- 1.1
SELECT c.Model, o.OfficeName, c.DailyRate, c.Status
FROM Cars c
INNER JOIN Offices o ON c.OfficeID = o.OfficeID;

-- 1.2
SELECT r.RentalID, cl.FullName, r.TotalCost, r.RentalStartDate
FROM Rentals r
INNER JOIN Clients cl ON r.ClientID = cl.ClientID;

-- 1.3
SELECT i.InsuranceID, r.RentalID, i.InsuranceType, i.Cost
FROM Insurances i
INNER JOIN Rentals r ON i.RentalID = r.RentalID;

-- 2.1
SELECT o.OfficeName, COUNT(c.CarID) AS CarCount
FROM Offices o
LEFT JOIN Cars c ON o.OfficeID = c.OfficeID
GROUP BY o.OfficeID, o.OfficeName;

-- 2.2
SELECT cl.FullName, COUNT(r.RentalID) AS RentalCount
FROM Clients cl
LEFT JOIN Rentals r ON cl.ClientID = r.ClientID
GROUP BY cl.ClientID, cl.FullName;

-- 3.1
SELECT c.Model, r.RentalID, r.TotalCost, r.RentalStartDate
FROM Rentals r
RIGHT JOIN Cars c ON r.CarID = c.CarID
ORDER BY c.Model;

-- 4.1
SELECT COALESCE(o.City, cl.City) AS City,
       COUNT(DISTINCT c.CarID) AS CarCount,
       COUNT(DISTINCT r.RentalID) AS RentalCount
FROM Offices o
FULL OUTER JOIN Cars c ON o.OfficeID = c.OfficeID
FULL OUTER JOIN Rentals r ON c.CarID = r.CarID
LEFT JOIN Clients cl ON r.ClientID = cl.ClientID
GROUP BY COALESCE(o.City, cl.City);

-- 5.1
SELECT 
    r.RentalID,
    cl.FullName AS ClientName,
    c.Model,
    o.OfficeName,
    i.InsuranceType,
    r.TotalCost,
    r.RentalStartDate
FROM Rentals r
INNER JOIN Clients cl ON r.ClientID = cl.ClientID
INNER JOIN Cars c ON r.CarID = c.CarID
INNER JOIN Offices o ON r.OfficeID = o.OfficeID
INNER JOIN Insurances i ON r.RentalID = i.RentalID
ORDER BY r.RentalStartDate;

-- 5.2
SELECT TOP 3
    o.OfficeName,
    COUNT(r.RentalID) AS RentalCount,
    SUM(r.TotalCost) AS TotalRevenue
FROM Offices o
INNER JOIN Rentals r ON o.OfficeID = r.OfficeID
INNER JOIN Cars c ON r.CarID = c.CarID
GROUP BY o.OfficeID, o.OfficeName
ORDER BY TotalRevenue DESC;

-- 6.1
SELECT 
    c1.Model AS Car1,
    c2.Model AS Car2,
    o.OfficeName
FROM Cars c1
INNER JOIN Cars c2 ON c1.OfficeID = c2.OfficeID AND c1.CarID < c2.CarID
INNER JOIN Offices o ON c1.OfficeID = o.OfficeID
ORDER BY o.OfficeName;

-- 7.1
SELECT 
    o.OfficeName,
    COUNT(c.CarID) AS CarCount,
    AVG(c.DailyRate) AS AvgDailyRate,
    SUM(r.TotalCost) AS TotalRentalRevenue
FROM Offices o
LEFT JOIN Cars c ON o.OfficeID = c.OfficeID
LEFT JOIN Rentals r ON c.CarID = r.CarID
GROUP BY o.OfficeID, o.OfficeName
ORDER BY TotalRentalRevenue DESC;

-- 7.2
SELECT 
    YEAR(r.RentalStartDate) AS RentalYear,
    MONTH(r.RentalStartDate) AS RentalMonth,
    COUNT(r.RentalID) AS RentalCount,
    SUM(r.TotalCost) AS TotalRevenue
FROM Rentals r
INNER JOIN Cars c ON r.CarID = c.CarID
GROUP BY YEAR(r.RentalStartDate), MONTH(r.RentalStartDate)
ORDER BY RentalYear, RentalMonth;