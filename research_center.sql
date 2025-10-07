CREATE DATABASE ResearchCenter;
GO
USE ResearchCenter;
GO

CREATE TABLE Laboratories (
    LabID INT IDENTITY(1,1) PRIMARY KEY,
    LabName NVARCHAR(100) NOT NULL,
    Location NVARCHAR(100)
);

CREATE TABLE Scientists (
    ScientistID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Specialty NVARCHAR(50),
    HireDate DATETIME DEFAULT GETDATE()
);

CREATE TABLE Research (
    ResearchID INT IDENTITY(1,1) PRIMARY KEY,
    LabID INT NOT NULL,
    ScientistID INT NOT NULL,
    ResearchTitle NVARCHAR(200) NOT NULL,
    StartDate DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (LabID) REFERENCES Laboratories(LabID),
    FOREIGN KEY (ScientistID) REFERENCES Scientists(ScientistID)
);

CREATE TABLE Grants (
    GrantID INT IDENTITY(1,1) PRIMARY KEY,
    ResearchID INT NOT NULL,
    GrantAmount DECIMAL(15,2),
    GrantDate DATETIME DEFAULT GETDATE(),
    Sponsor NVARCHAR(100),
    FOREIGN KEY (ResearchID) REFERENCES Research(ResearchID)
);

CREATE TABLE Publications (
    PublicationID INT IDENTITY(1,1) PRIMARY KEY,
    ResearchID INT NOT NULL,
    ScientistID INT NOT NULL,
    Title NVARCHAR(200) NOT NULL,
    PublicationDate DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (ResearchID) REFERENCES Research(ResearchID),
    FOREIGN KEY (ScientistID) REFERENCES Scientists(ScientistID)
);

INSERT INTO Laboratories (LabName, Location) VALUES
('Физическая лаборатория', 'Москва'),
('Химическая лаборатория', 'Новосибирск'),
('Биологическая лаборатория', 'Санкт-Петербург');

INSERT INTO Scientists (FullName, Specialty, HireDate) VALUES
('Иван Соколов', 'Физика', '2023-01-01'),
('Анна Петрова', 'Химия', '2023-02-01'),
('Сергей Иванов', 'Биология', '2023-03-01'),
('Елена Козлова', 'Физика', '2023-04-01');

INSERT INTO Research (LabID, ScientistID, ResearchTitle, StartDate) VALUES
(1, 1, 'Квантовая механика', '2024-06-01'),
(2, 2, 'Синтез полимеров', '2024-06-02'),
(3, 3, 'Генная инженерия', '2024-06-03'),
(1, 4, 'Термодинамика', '2024-06-04'),
(2, 2, 'Анализ катализаторов', '2024-06-05');

INSERT INTO Grants (ResearchID, GrantAmount, GrantDate, Sponsor) VALUES
(1, 5000000.00, '2024-06-01', 'Научный фонд'),
(2, 3000000.00, '2024-06-02', 'ХимТех'),
(3, 4000000.00, '2024-06-03', 'БиоФонд'),
(4, 2000000.00, '2024-06-04', 'ФизТех'),
(5, 2500000.00, '2024-06-05', 'ХимТех');

INSERT INTO Publications (ResearchID, ScientistID, Title, PublicationDate) VALUES
(1, 1, 'Квантовая теория поля', '2024-06-02'),
(2, 2, 'Новые полимеры', '2024-06-03'),
(3, 3, 'Генная модификация', '2024-06-04'),
(4, 4, 'Тепловые процессы', '2024-06-05'),
(5, 2, 'Катализаторы реакции', '2024-06-06');

-- 1.1
SELECT r.ResearchTitle, l.LabName, r.StartDate
FROM Research r
INNER JOIN Laboratories l ON r.LabID = l.LabID;

-- 1.2
SELECT p.PublicationID, s.FullName, p.Title, p.PublicationDate
FROM Publications p
INNER JOIN Scientists s ON p.ScientistID = s.ScientistID;

-- 1.3
SELECT g.GrantID, r.ResearchTitle, g.GrantAmount, g.Sponsor
FROM Grants g
INNER JOIN Research r ON g.ResearchID = r.ResearchID;

-- 2.1
SELECT l.LabName, COUNT(r.ResearchID) AS ResearchCount
FROM Laboratories l
LEFT JOIN Research r ON l.LabID = r.LabID
GROUP BY l.LabID, l.LabName;

-- 2.2
SELECT s.FullName, COUNT(p.PublicationID) AS PublicationCount
FROM Scientists s
LEFT JOIN Publications p ON s.ScientistID = p.ScientistID
GROUP BY s.ScientistID, s.FullName;

-- 3.1
SELECT r.ResearchTitle, p.PublicationID, p.Title, p.PublicationDate
FROM Publications p
RIGHT JOIN Research r ON p.ResearchID = r.ResearchID
ORDER BY r.ResearchTitle;

-- 4.1
SELECT l.Location,
       COUNT(DISTINCT r.ResearchID) AS ResearchCount,
       COUNT(DISTINCT g.GrantID) AS GrantCount
FROM Laboratories l
FULL OUTER JOIN Research r ON l.LabID = r.LabID
LEFT JOIN Grants g ON r.ResearchID = g.ResearchID
GROUP BY l.Location;

-- 5.1
SELECT 
    p.PublicationID,
    s.FullName AS ScientistName,
    r.ResearchTitle,
    l.LabName,
    p.Title,
    p.PublicationDate
FROM Publications p
INNER JOIN Scientists s ON p.ScientistID = s.ScientistID
INNER JOIN Research r ON p.ResearchID = r.ResearchID
INNER JOIN Laboratories l ON r.LabID = l.LabID
ORDER BY p.PublicationDate;

-- 5.2
SELECT TOP 3
    s.FullName,
    COUNT(p.PublicationID) AS PublicationCount,
    SUM(g.GrantAmount) AS TotalGrants
FROM Scientists s
INNER JOIN Publications p ON s.ScientistID = p.ScientistID
INNER JOIN Research r ON p.ResearchID = r.ResearchID
INNER JOIN Grants g ON r.ResearchID = g.ResearchID
GROUP BY s.ScientistID, s.FullName
ORDER BY PublicationCount DESC;

-- 6.1
SELECT 
    s1.FullName AS Scientist1,
    s2.FullName AS Scientist2,
    s1.Specialty
FROM Scientists s1
INNER JOIN Scientists s2 ON s1.Specialty = s2.Specialty AND s1.ScientistID < s2.ScientistID
ORDER BY s1.Specialty;

-- 7.1
SELECT 
    l.LabName,
    COUNT(r.ResearchID) AS ResearchCount,
    AVG(g.GrantAmount) AS AvgGrantAmount,
    COUNT(p.PublicationID) AS PublicationCount
FROM Laboratories l
LEFT JOIN Research r ON l.LabID = r.LabID
LEFT JOIN Grants g ON r.ResearchID = g.ResearchID
LEFT JOIN Publications p ON r.ResearchID = p.ResearchID
GROUP BY l.LabID, l.LabName
ORDER BY PublicationCount DESC;

-- 7.2
SELECT 
    YEAR(p.PublicationDate) AS PublicationYear,
    MONTH(p.PublicationDate) AS PublicationMonth,
    COUNT(p.PublicationID) AS PublicationCount,
    COUNT(DISTINCT r.ResearchID) AS ResearchCount
FROM Publications p
INNER JOIN Research r ON p.ResearchID = r.ResearchID
GROUP BY YEAR(p.PublicationDate), MONTH(p.PublicationDate)
ORDER BY PublicationYear, PublicationMonth;