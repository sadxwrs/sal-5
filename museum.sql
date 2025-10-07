CREATE DATABASE Museum;
GO
USE Museum;
GO

CREATE TABLE Halls (
    HallID INT IDENTITY(1,1) PRIMARY KEY,
    HallName NVARCHAR(100) NOT NULL,
    Capacity INT NOT NULL
);

CREATE TABLE Visitors (
    VisitorID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Phone NVARCHAR(20),
    City NVARCHAR(50)
);

CREATE TABLE Exhibits (
    ExhibitID INT IDENTITY(1,1) PRIMARY KEY,
    ExhibitName NVARCHAR(100) NOT NULL,
    HallID INT NOT NULL,
    Description NVARCHAR(500),
    FOREIGN KEY (HallID) REFERENCES Halls(HallID)
);

CREATE TABLE Exhibitions (
    ExhibitionID INT IDENTITY(1,1) PRIMARY KEY,
    HallID INT NOT NULL,
    ExhibitionName NVARCHAR(100) NOT NULL,
    StartDate DATETIME DEFAULT GETDATE(),
    EndDate DATETIME,
    FOREIGN KEY (HallID) REFERENCES Halls(HallID)
);

CREATE TABLE Tickets (
    TicketID INT IDENTITY(1,1) PRIMARY KEY,
    VisitorID INT NOT NULL,
    ExhibitionID INT NOT NULL,
    PurchaseDate DATETIME DEFAULT GETDATE(),
    Price DECIMAL(10,2),
    FOREIGN KEY (VisitorID) REFERENCES Visitors(VisitorID),
    FOREIGN KEY (ExhibitionID) REFERENCES Exhibitions(ExhibitionID)
);

INSERT INTO Halls (HallName, Capacity) VALUES
('Зал 1', 100),
('Зал 2', 50),
('Зал 3', 80);

INSERT INTO Visitors (FullName, Phone, City) VALUES
('Иван Соколов', '+7-915-123-4567', 'Москва'),
('Мария Попова', '+7-921-987-6543', 'Санкт-Петербург'),
('Сергей Козлов', '+7-916-555-0123', 'Казань'),
('Анна Иванова', '+7-495-777-8888', 'Москва');

INSERT INTO Exhibits (ExhibitName, HallID, Description) VALUES
('Картина Мона Лиза', 1, 'Шедевр Леонардо да Винчи'),
('Статуя Венеры', 2, 'Античная скульптура'),
('Доспехи рыцаря', 3, 'Средневековые доспехи'),
('Египетский саркофаг', 1, 'Артефакт Древнего Египта'),
('Ваза династии Мин', 2, 'Китайская керамика');

INSERT INTO Exhibitions (HallID, ExhibitionName, StartDate, EndDate) VALUES
(1, 'Ренессанс', '2024-07-01', '2024-08-01'),
(2, 'Античность', '2024-07-02', '2024-08-02'),
(3, 'Средневековье', '2024-07-03', '2024-08-03'),
(1, 'Древний Египет', '2024-07-04', '2024-08-04'),
(2, 'Китайская культура', '2024-07-05', '2024-08-05');

INSERT INTO Tickets (VisitorID, ExhibitionID, PurchaseDate, Price) VALUES
(1, 1, '2024-07-01', 500.00),
(2, 2, '2024-07-02', 400.00),
(3, 3, '2024-07-03', 450.00),
(4, 4, '2024-07-04', 600.00),
(2, 5, '2024-07-05', 350.00);

-- 1.1
SELECT e.ExhibitName, h.HallName, e.Description
FROM Exhibits e
INNER JOIN Halls h ON e.HallID = h.HallID;

-- 1.2
SELECT t.TicketID, v.FullName, t.Price, t.PurchaseDate
FROM Tickets t
INNER JOIN Visitors v ON t.VisitorID = v.VisitorID;

-- 1.3
SELECT ex.ExhibitionName, h.HallName, ex.StartDate, ex.EndDate
FROM Exhibitions ex
INNER JOIN Halls h ON ex.HallID = h.HallID;

-- 2.1
SELECT h.HallName, h.Capacity, COUNT(e.ExhibitID) AS ExhibitCount
FROM Halls h
LEFT JOIN Exhibits e ON h.HallID = e.HallID
GROUP BY h.HallID, h.HallName, h.Capacity;

-- 2.2
SELECT v.FullName, COUNT(t.TicketID) AS TicketCount
FROM Visitors v
LEFT JOIN Tickets t ON v.VisitorID = t.VisitorID
GROUP BY v.VisitorID, v.FullName;

-- 3.1
SELECT ex.ExhibitionName, t.TicketID, t.Price, t.PurchaseDate
FROM Tickets t
RIGHT JOIN Exhibitions ex ON t.ExhibitionID = ex.ExhibitionID
ORDER BY ex.ExhibitionName;

-- 4.1
SELECT COALESCE(v.City, h.City) AS City,
       COUNT(DISTINCT e.ExhibitID) AS ExhibitCount,
       COUNT(DISTINCT t.TicketID) AS TicketCount
FROM Visitors v
FULL OUTER JOIN Tickets t ON v.VisitorID = t.VisitorID
FULL OUTER JOIN Exhibitions ex ON t.ExhibitionID = ex.ExhibitionID
LEFT JOIN Halls h ON ex.HallID = h.HallID
GROUP BY COALESCE(v.City, h.City);

-- 5.1
SELECT 
    t.TicketID,
    v.FullName AS VisitorName,
    ex.ExhibitionName,
    h.HallName,
    t.Price,
    t.PurchaseDate
FROM Tickets t
INNER JOIN Visitors v ON t.VisitorID = v.VisitorID
INNER JOIN Exhibitions ex ON t.ExhibitionID = ex.ExhibitionID
INNER JOIN Halls h ON ex.HallID = h.HallID
ORDER BY t.PurchaseDate;

-- 5.2
SELECT TOP 3
    h.HallName,
    COUNT(t.TicketID) AS TicketCount,
    SUM(t.Price) AS TotalRevenue
FROM Halls h
INNER JOIN Exhibitions ex ON h.HallID = ex.HallID
INNER JOIN Tickets t ON ex.ExhibitionID = t.ExhibitionID
GROUP BY h.HallID, h.HallName
ORDER BY TotalRevenue DESC;

-- 6.1
SELECT 
    e1.ExhibitName AS Exhibit1,
    e2.ExhibitName AS Exhibit2,
    h.HallName
FROM Exhibits e1
INNER JOIN Exhibits e2 ON e1.HallID = e2.HallID AND e1.ExhibitID < e2.ExhibitID
INNER JOIN Halls h ON e1.HallID = h.HallID
ORDER BY h.HallName;

-- 7.1
SELECT 
    h.HallName,
    COUNT(e.ExhibitID) AS ExhibitCount,
    COUNT(ex.ExhibitionID) AS ExhibitionCount,
    SUM(t.Price) AS TotalTicketRevenue
FROM Halls h
LEFT JOIN Exhibits e ON h.HallID = e.HallID
LEFT JOIN Exhibitions ex ON h.HallID = ex.HallID
LEFT JOIN Tickets t ON ex.ExhibitionID = t.ExhibitionID
GROUP BY h.HallID, h.HallName
ORDER BY TotalTicketRevenue DESC;

-- 7.2
SELECT 
    YEAR(t.PurchaseDate) AS PurchaseYear,
    MONTH(t.PurchaseDate) AS PurchaseMonth,
    COUNT(t.TicketID) AS TicketCount,
    SUM(t.Price) AS TotalRevenue
FROM Tickets t
INNER JOIN Exhibitions ex ON t.ExhibitionID = ex.ExhibitionID
GROUP BY YEAR(t.PurchaseDate), MONTH(t.PurchaseDate)
ORDER BY PurchaseYear, PurchaseMonth;