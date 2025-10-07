CREATE DATABASE SocialNetwork;
GO
USE SocialNetwork;
GO

CREATE TABLE Users (
    UserID INT IDENTITY(1,1) PRIMARY KEY,
    Username NVARCHAR(50) NOT NULL,
    Email NVARCHAR(100) UNIQUE NOT NULL,
    RegistrationDate DATETIME DEFAULT GETDATE(),
    City NVARCHAR(50)
);

CREATE TABLE Posts (
    PostID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT NOT NULL,
    Content NVARCHAR(500) NOT NULL,
    PostDate DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (UserID) REFERENCES Users(UserID)
);

CREATE TABLE Comments (
    CommentID INT IDENTITY(1,1) PRIMARY KEY,
    PostID INT NOT NULL,
    UserID INT NOT NULL,
    Content NVARCHAR(200) NOT NULL,
    CommentDate DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (PostID) REFERENCES Posts(PostID),
    FOREIGN KEY (UserID) REFERENCES Users(UserID)
);

CREATE TABLE Likes (
    LikeID INT IDENTITY(1,1) PRIMARY KEY,
    PostID INT NOT NULL,
    UserID INT NOT NULL,
    LikeDate DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (PostID) REFERENCES Posts(PostID),
    FOREIGN KEY (UserID) REFERENCES Users(UserID)
);

CREATE TABLE Friends (
    FriendshipID INT IDENTITY(1,1) PRIMARY KEY,
    UserID1 INT NOT NULL,
    UserID2 INT NOT NULL,
    FriendshipDate DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (UserID1) REFERENCES Users(UserID),
    FOREIGN KEY (UserID2) REFERENCES Users(UserID)
);

INSERT INTO Users (Username, Email, City) VALUES
('Alex', 'alex@email.com', 'Москва'),
('Maria', 'maria@email.com', 'Санкт-Петербург'),
('Dmitry', 'dmitry@email.com', 'Казань'),
('Anna', 'anna@email.com', 'Москва'),
('Sergey', 'sergey@email.com', 'Новосибирск');

INSERT INTO Posts (UserID, Content, PostDate) VALUES
(1, 'Первый пост!', '2024-03-01'),
(2, 'Отличный день!', '2024-03-02'),
(3, 'Новости технологий', '2024-03-03'),
(1, 'Новое фото', '2024-03-04'),
(4, 'Советы по путешествиям', '2024-03-05');

INSERT INTO Comments (PostID, UserID, Content, CommentDate) VALUES
(1, 2, 'Круто!', '2024-03-01'),
(2, 3, 'Рад за тебя!', '2024-03-02'),
(3, 1, 'Интересно!', '2024-03-03'),
(4, 4, 'Классное фото', '2024-03-04'),
(5, 2, 'Полезные советы', '2024-03-05');

INSERT INTO Likes (PostID, UserID, LikeDate) VALUES
(1, 3, '2024-03-01'),
(2, 1, '2024-03-02'),
(3, 4, '2024-03-03'),
(4, 2, '2024-03-04'),
(5, 3, '2024-03-05');

INSERT INTO Friends (UserID1, UserID2, FriendshipDate) VALUES
(1, 2, '2024-03-01'),
(1, 3, '2024-03-02'),
(2, 4, '2024-03-03'),
(3, 4, '2024-03-04'),
(4, 5, '2024-03-05');

-- 1.1
SELECT p.PostID, u.Username, p.Content, p.PostDate
FROM Posts p
INNER JOIN Users u ON p.UserID = u.UserID;

-- 1.2
SELECT c.CommentID, u.Username, p.Content AS PostContent, c.Content AS CommentContent
FROM Comments c
INNER JOIN Users u ON c.UserID = u.UserID
INNER JOIN Posts p ON c.PostID = p.PostID;

-- 1.3
SELECT l.LikeID, u.Username, p.Content AS PostContent, l.LikeDate
FROM Likes l
INNER JOIN Users u ON l.UserID = u.UserID
INNER JOIN Posts p ON l.PostID = p.PostID;

-- 2.1
SELECT u.Username, COUNT(p.PostID) AS PostCount
FROM Users u
LEFT JOIN Posts p ON u.UserID = p.UserID
GROUP BY u.UserID, u.Username;

-- 2.2
SELECT p.Content, COUNT(c.CommentID) AS CommentCount
FROM Posts p
LEFT JOIN Comments c ON p.PostID = c.PostID
GROUP BY p.PostID, p.Content;

-- 3.1
SELECT u.Username, l.LikeID, l.LikeDate
FROM Likes l
RIGHT JOIN Users u ON l.UserID = u.UserID
ORDER BY u.Username;

-- 4.1
SELECT COALESCE(u1.City, u2.City) AS City,
       COUNT(DISTINCT f.UserID1) AS FriendshipsStarted,
       COUNT(DISTINCT p.UserID) AS PostAuthors
FROM Friends f
FULL OUTER JOIN Users u1 ON f.UserID1 = u1.UserID
FULL OUTER JOIN Users u2 ON f.UserID2 = u2.UserID
LEFT JOIN Posts p ON u1.UserID = p.UserID
GROUP BY COALESCE(u1.City, u2.City);

-- 5.1
SELECT 
    p.PostID,
    u1.Username AS PostAuthor,
    u2.Username AS CommentAuthor,
    p.Content AS PostContent,
    c.Content AS CommentContent,
    c.CommentDate
FROM Posts p
INNER JOIN Users u1 ON p.UserID = u1.UserID
INNER JOIN Comments c ON p.PostID = c.PostID
INNER JOIN Users u2 ON c.UserID = u2.UserID
ORDER BY p.PostDate;

-- 5.2
SELECT TOP 3
    u.Username,
    COUNT(p.PostID) AS PostCount,
    COUNT(c.CommentID) AS CommentCount,
    COUNT(l.LikeID) AS LikeCount
FROM Users u
INNER JOIN Posts p ON u.UserID = p.UserID
INNER JOIN Comments c ON p.PostID = c.PostID
INNER JOIN Likes l ON p.PostID = l.PostID
GROUP BY u.UserID, u.Username
ORDER BY LikeCount DESC;

-- 6.1
SELECT 
    u1.Username AS User1,
    u2.Username AS User2,
    u1.City
FROM Users u1
INNER JOIN Users u2 ON u1.City = u2.City AND u1.UserID < u2.UserID
ORDER BY u1.City;

-- 7.1
SELECT 
    u.Username,
    COUNT(p.PostID) AS PostCount,
    COUNT(c.CommentID) AS CommentsReceived,
    COUNT(l.LikeID) AS LikesReceived
FROM Users u
LEFT JOIN Posts p ON u.UserID = p.UserID
LEFT JOIN Comments c ON p.PostID = c.PostID
LEFT JOIN Likes l ON p.PostID = l.PostID
GROUP BY u.UserID, u.Username
ORDER BY LikesReceived DESC;

-- 7.2
SELECT 
    YEAR(p.PostDate) AS PostYear,
    MONTH(p.PostDate) AS PostMonth,
    COUNT(p.PostID) AS PostCount,
    COUNT(DISTINCT c.CommentID) AS CommentCount,
    COUNT(DISTINCT l.LikeID) AS LikeCount
FROM Posts p
INNER JOIN Comments c ON p.PostID = c.PostID
INNER JOIN Likes l ON p.PostID = l.PostID
GROUP BY YEAR(p.PostDate), MONTH(p.PostDate)
ORDER BY PostYear, PostMonth;