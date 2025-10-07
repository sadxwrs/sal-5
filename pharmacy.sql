CREATE DATABASE Pharmacy;
GO
USE Pharmacy;
GO

CREATE TABLE Medicines (
    MedicineID INT IDENTITY(1,1) PRIMARY KEY,
    MedicineName NVARCHAR(100) NOT NULL,
    Price DECIMAL(10,2) NOT NULL,
    StockQuantity INT DEFAULT 0,
    Description NVARCHAR(500)
);

CREATE TABLE Doctors (
    DoctorID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Specialty NVARCHAR(50),
    Phone NVARCHAR(20)
);

CREATE TABLE Clients (
    ClientID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Phone NVARCHAR(20),
    RegistrationDate DATETIME DEFAULT GETDATE()
);

CREATE TABLE Prescriptions (
    PrescriptionID INT IDENTITY(1,1) PRIMARY KEY,
    ClientID INT NOT NULL,
    DoctorID INT NOT NULL,
    MedicineID INT NOT NULL,
    PrescriptionDate DATETIME DEFAULT GETDATE(),
    Quantity INT NOT NULL,
    FOREIGN KEY (ClientID) REFERENCES Clients(ClientID),
    FOREIGN KEY (DoctorID) REFERENCES Doctors(DoctorID),
    FOREIGN KEY (MedicineID) REFERENCES Medicines(MedicineID)
);

CREATE TABLE Sales (
    SaleID INT IDENTITY(1,1) PRIMARY KEY,
    ClientID INT NOT NULL,
    MedicineID INT NOT NULL,
    SaleDate DATETIME DEFAULT GETDATE(),
    Quantity INT NOT NULL,
    TotalPrice DECIMAL(10,2),
    FOREIGN KEY (ClientID) REFERENCES Clients(ClientID),
    FOREIGN KEY (MedicineID) REFERENCES Medicines(MedicineID)
);

INSERT INTO Medicines (MedicineName, Price, StockQuantity, Description) VALUES
('Парацетамол', 50.00, 200, 'Обезболивающее'),
('Ибупрофен', 80.00, 150, 'Противовоспалительное'),
('Амоксициллин', 120.00, 100, 'Антибиотик'),
('Лоратадин', 60.00, 180, 'Антигистаминное'),
('Омепразол', 90.00, 120, 'Против язвы');

INSERT INTO Doctors (FullName, Specialty, Phone) VALUES
('Иванов Петр', 'Терапевт', '+7-495-111-2222'),
('Смирнова Анна', 'Педиатр', '+7-495-333-4444'),
('Козлов Сергей', 'Кардиолог', '+7-495-555-6666'),
('Петрова Елена', 'Невролог', '+7-495-777-8888');

INSERT INTO Clients (FullName, Phone) VALUES
('Алексей Сидоров', '+7-915-123-4567'),
('Мария Кузнецова', '+7-921-987-6543'),
('Дмитрий Попов', '+7-916-555-0123'),
('Ольга Морозова', '+7-495-777-8888'),
('Игорь Васильев', '+7-903-111-2222');

INSERT INTO Prescriptions (ClientID, DoctorID, MedicineID, PrescriptionDate, Quantity) VALUES
(1, 1, 1, '2024-04-01', 10),
(2, 2, 2, '2024-04-02', 15),
(3, 3, 3, '2024-04-03', 5),
(4, 1, 4, '2024-04-04', 20),
(5, 4, 5, '2024-04-05', 10);

INSERT INTO Sales (ClientID, MedicineID, SaleDate, Quantity, TotalPrice) VALUES
(1, 1, '2024-04-01', 5, 250.00),
(2, 2, '2024-04-02', 10, 800.00),
(3, 3, '2024-04-03', 3, 360.00),
(4, 4, '2024-04-04', 10, 600.00),
(5, 5, '2024-04-05', 5, 450.00);

-- 1.1
SELECT m.MedicineName, s.Quantity, s.TotalPrice, s.SaleDate
FROM Sales s
INNER JOIN Medicines m ON s.MedicineID = m.MedicineID;

-- 1.2
SELECT p.PrescriptionID, c.FullName AS ClientName, d.FullName AS DoctorName
FROM Prescriptions p
INNER JOIN Clients c ON p.ClientID = c.ClientID
INNER JOIN Doctors d ON p.DoctorID = d.DoctorID;

-- 1.3
SELECT s.SaleID, c.FullName, m.MedicineName, s.Quantity
FROM Sales s
INNER JOIN Clients c ON s.ClientID = c.ClientID
INNER JOIN Medicines m ON s.MedicineID = m.MedicineID;

-- 2.1
SELECT m.MedicineName, m.StockQuantity, COUNT(s.SaleID) AS SaleCount
FROM Medicines m
LEFT JOIN Sales s ON m.MedicineID = s.MedicineID
GROUP BY m.MedicineID, m.MedicineName, m.StockQuantity;

-- 2.2
SELECT c.FullName, COUNT(p.PrescriptionID) AS PrescriptionCount
FROM Clients c
LEFT JOIN Prescriptions p ON c.ClientID = p.ClientID
GROUP BY c.ClientID, c.FullName;

-- 3.1
SELECT m.MedicineName, p.PrescriptionID, p.Quantity, p.PrescriptionDate
FROM Prescriptions p
RIGHT JOIN Medicines m ON p.MedicineID = m.MedicineID
ORDER BY m.MedicineName;

-- 4.1
SELECT d.Specialty,
       COUNT(DISTINCT p.PrescriptionID) AS PrescriptionCount,
       COUNT(DISTINCT s.SaleID) AS SaleCount
FROM Doctors d
FULL OUTER JOIN Prescriptions p ON d.DoctorID = p.DoctorID
FULL OUTER JOIN Sales s ON p.MedicineID = s.MedicineID
GROUP BY d.Specialty;

-- 5.1
SELECT 
    s.SaleID,
    c.FullName AS ClientName,
    m.MedicineName,
    d.FullName AS DoctorName,
    s.Quantity,
    s.TotalPrice,
    s.SaleDate
FROM Sales s
INNER JOIN Clients c ON s.ClientID = c.ClientID
INNER JOIN Medicines m ON s.MedicineID = m.MedicineID
INNER JOIN Prescriptions p ON m.MedicineID = p.MedicineID AND c.ClientID = p.ClientID
INNER JOIN Doctors d ON p.DoctorID = d.DoctorID
ORDER BY s.SaleDate;

-- 5.2
SELECT TOP 3
    m.MedicineName,
    SUM(s.Quantity) AS TotalSold,
    SUM(s.TotalPrice) AS TotalRevenue
FROM Medicines m
INNER JOIN Sales s ON m.MedicineID = s.MedicineID
INNER JOIN Prescriptions p ON m.MedicineID = p.MedicineID
GROUP BY m.MedicineID, m.MedicineName
ORDER BY TotalSold DESC;

-- 6.1
SELECT 
    c1.FullName AS Client1,
    c2.FullName AS Client2,
    COUNT(p1.PrescriptionID) AS SharedPrescriptions
FROM Clients c1
INNER JOIN Clients c2 ON c1.ClientID < c2.ClientID
INNER JOIN Prescriptions p1 ON c1.ClientID = p1.ClientID
INNER JOIN Prescriptions p2 ON c2.ClientID = p2.ClientID AND p1.MedicineID = p2.MedicineID
GROUP BY c1.ClientID, c1.FullName, c2.ClientID, c2.FullName
ORDER BY SharedPrescriptions DESC;

-- 7.1
SELECT 
    d.FullName,
    d.Specialty,
    COUNT(p.PrescriptionID) AS PrescriptionCount,
    SUM(s.Quantity) AS TotalSold
FROM Doctors d
LEFT JOIN Prescriptions p ON d.DoctorID = p.DoctorID
LEFT JOIN Sales s ON p.MedicineID = s.MedicineID
GROUP BY d.DoctorID, d.FullName, d.Specialty
ORDER BY TotalSold DESC;

-- 7.2
SELECT 
    YEAR(s.SaleDate) AS SaleYear,
    MONTH(s.SaleDate) AS SaleMonth,
    COUNT(s.SaleID) AS SaleCount,
    SUM(s.Quantity) AS TotalQuantity,
    SUM(s.TotalPrice) AS TotalRevenue
FROM Sales s
INNER JOIN Medicines m ON s.MedicineID = m.MedicineID
GROUP BY YEAR(s.SaleDate), MONTH(s.SaleDate)
ORDER BY SaleYear, SaleMonth;