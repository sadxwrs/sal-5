CREATE DATABASE Newspaper;
GO
USE Newspaper;
GO

CREATE TABLE Rubrics (
    RubricID INT IDENTITY(1,1) PRIMARY KEY,
    RubricName NVARCHAR(100) NOT NULL,
    Description NVARCHAR(200)
);

CREATE TABLE Editors (
    EditorID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Phone NVARCHAR(20),
    HireDate DATETIME DEFAULT GETDATE()
);

CREATE TABLE Authors (
    AuthorID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(100),
    City NVARCHAR(50)
);

CREATE TABLE Issues (
    IssueID INT IDENTITY(1,1) PRIMARY KEY,
    EditorID INT NOT NULL,
    IssueNumber NVARCHAR(20) NOT NULL,
    PublicationDate DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (EditorID) REFERENCES Editors(EditorID)
);

CREATE TABLE Articles (
    ArticleID INT IDENTITY(1,1) PRIMARY KEY,
    IssueID INT NOT NULL,
    AuthorID INT NOT NULL,
    RubricID INT NOT NULL,
    Title NVARCHAR(200) NOT NULL,
    WordCount INT NOT NULL,
    FOREIGN KEY (IssueID) REFERENCES Issues(IssueID),
    FOREIGN KEY (AuthorID) REFERENCES Authors(AuthorID),
    FOREIGN KEY (RubricID) REFERENCES Rubrics(RubricID)
);

INSERT INTO Rubrics (RubricName, Description) VALUES
('Новости', 'Текущие события'),
('Наука', 'Научные открытия'),
('Культура', 'Искусство и культура'),
('Спорт', 'Спортивные события');

INSERT INTO Editors (FullName, Phone) VALUES
('Петр Смирнов', '+7-495-123-4567'),
('Анна Иванова', '+7-812-987-6543'),
('Сергей Козлов', '+7-495-555-0123'),
('Елена Попова', '+7-495-777-8888');

INSERT INTO Authors (FullName, Email, City) VALUES
('Иван Петров', 'ivan@email.com', 'Москва'),
('Мария Сидорова', 'maria@email.com', 'Санкт-Петербург'),
('Дмитрий Морозов', 'dmitry@email.com', 'Казань'),
('Ольга Кузнецова', 'olga@email.com', 'Москва');

INSERT INTO Issues (EditorID, IssueNumber, PublicationDate) VALUES
(1, '2024-01', '2024-06-01'),
(2, '2024-02', '2024-06-08'),
(3, '2024-03', '2024-06-15'),
(4, '2024-04', '2024-06-22'),
(1, '2024-05', '2024-06-29');

INSERT INTO Articles (IssueID, AuthorID, RubricID, Title, WordCount) VALUES
(1, 1, 1, 'Новые законы 2024', 500),
(2, 2, 2, 'Открытие в физике', 800),
(3, 3, 3, 'Выставка искусства', 600),
(4, 4, 4, 'Олимпийские игры', 700),
(5, 1, 1, 'Экономический прогноз', 550);

-- 1.1
SELECT a.Title, r.RubricName, a.WordCount
FROM Articles a
INNER JOIN Rubrics r ON a.RubricID = r.RubricID;

-- 1.2
SELECT a.Title, au.FullName AS AuthorName, i.IssueNumber
FROM Articles a
INNER JOIN Authors au ON a.AuthorID = au.AuthorID
INNER JOIN Issues i ON a.IssueID = i.IssueID;

-- 1.3
SELECT i.IssueNumber, e.FullName AS EditorName, i.PublicationDate
FROM Issues i
INNER JOIN Editors e ON i.EditorID = e.EditorID;

-- 2.1
SELECT r.RubricName, COUNT(a.ArticleID) AS ArticleCount
FROM Rubrics r
LEFT JOIN Articles a ON r.RubricID = a.RubricID
GROUP BY r.RubricID, r.RubricName;

-- 2.2
SELECT au.FullName, COUNT(a.ArticleID) AS ArticleCount
FROM Authors au
LEFT JOIN Articles a ON au.AuthorID = a.AuthorID
GROUP BY au.AuthorID, au.FullName;

-- 3.1
SELECT a.Title, i.IssueNumber, i.PublicationDate
FROM Articles a
RIGHT JOIN Issues i ON a.IssueID = i.IssueID
ORDER BY i.PublicationDate;

-- 4.1
SELECT COALESCE(au.City, e.City) AS City,
       COUNT(DISTINCT a.AuthorID) AS AuthorCount,
       COUNT(DISTINCT i.EditorID) AS EditorCount
FROM Authors au
FULL OUTER JOIN Articles a ON au.AuthorID = a.AuthorID
FULL OUTER JOIN Issues i ON a.IssueID = i.IssueID
LEFT JOIN Editors e ON i.EditorID = e.EditorID
GROUP BY COALESCE(au.City, e.City);

-- 5.1
SELECT 
    a.Title,
    au.FullName AS AuthorName,
    e.FullName AS EditorName,
    r.RubricName,
    i.IssueNumber,
    a.WordCount
FROM Articles a
INNER JOIN Authors au ON a.AuthorID = au.AuthorID
INNER JOIN Issues i ON a.IssueID = i.IssueID
INNER JOIN Editors e ON i.EditorID = e.EditorID
INNER JOIN Rubrics r ON a.RubricID = r.RubricID
ORDER BY i.PublicationDate;

-- 5.2
SELECT TOP 3
    r.RubricName,
    COUNT(a.ArticleID) AS ArticleCount,
    SUM(a.WordCount) AS TotalWords
FROM Rubrics r
INNER JOIN Articles a ON r.RubricID = a.RubricID
INNER JOIN Issues i ON a.IssueID = i.IssueID
GROUP BY r.RubricID, r.RubricName
ORDER BY ArticleCount DESC;

-- 6.1
SELECT 
    a1.Title AS Article1,
    a2.Title AS Article2,
    r.RubricName
FROM Articles a1
INNER JOIN Articles a2 ON a1.RubricID = a2.RubricID AND a1.ArticleID < a2.ArticleID
INNER JOIN Rubrics r ON a1.RubricID = r.RubricID
ORDER BY r.RubricName;

-- 7.1
SELECT 
    e.FullName,
    COUNT(i.IssueID) AS IssueCount,
    COUNT(a.ArticleID) AS ArticleCount,
    SUM(a.WordCount) AS TotalWords
FROM Editors e
LEFT JOIN Issues i ON e.EditorID = i.EditorID
LEFT JOIN Articles a ON i.IssueID = a.IssueID
GROUP BY e.EditorID, e.FullName
ORDER BY ArticleCount DESC;

-- 7.2
SELECT 
    YEAR(i.PublicationDate) AS PublicationYear,
    MONTH(i.PublicationDate) AS PublicationMonth,
    COUNT(i.IssueID) AS IssueCount,
    COUNT(a.ArticleID) AS ArticleCount,
    SUM(a.WordCount) AS TotalWords
FROM Issues i
INNER JOIN Articles a ON i.IssueID = a.IssueID
GROUP BY YEAR(i.PublicationDate), MONTH(i.PublicationDate)
ORDER BY PublicationYear, PublicationMonth;