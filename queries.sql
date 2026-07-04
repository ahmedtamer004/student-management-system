
USE EduTrack;

-- 2. THE 8 REQUIRED QUERIES

-- [QUERY 1: AGGREGATE] 
-- Counts total records for each attendance status
SELECT [Status], COUNT(RecordID) AS Total_Count 
FROM AttendanceRecord 
GROUP BY [Status];

-- [QUERY 2: AGGREGATE]
-- Calculates Average GPA per Major
SELECT Major, AVG(GPA) AS Average_GPA 
FROM Student 
GROUP BY Major;

-- [QUERY 3: SUB-QUERY]
-- Finds students with a GPA higher than the average of all students
SELECT Name, GPA 
FROM Student 
WHERE GPA > (SELECT AVG(GPA) FROM Student);

-- [QUERY 4: SUB-QUERY]
-- Finds Instructors in the Computer Science department using a sub-query
SELECT Name 
FROM Instructor 
WHERE DepartmentID = (SELECT DepartmentID FROM Department WHERE name = 'Computer Science');

-- [QUERY 5: JOIN > 2 TABLES]
-- Join Student, Record, Session, and Course to see who attended what

SELECT S.Name, C.Title, AR.[Status], AR.TimeStamp
FROM Student S
JOIN AttendanceRecord AR ON S.StudentId = AR.StudentID
JOIN AttendanceSession ASess ON AR.SessionID = ASess.SessionID
JOIN Course C ON ASess.CourseID = C.CourseID;

-- [QUERY 6: JOIN > 2 TABLES]
-- Join Instructor, Session, and Location to show the teaching schedule
SELECT I.Name AS Instructor, L.HallName, ASess.StartTime
FROM Instructor I
JOIN AttendanceSession ASess ON I.InstructorID = ASess.InstructorID
JOIN Location L ON ASess.LocationID = L.LocationID;

-- [QUERY 7: NON-TRIVIAL FILTER]
-- Joins User and Student to find students with university emails
SELECT S.Name, U.Email, S.Major
FROM Student S
JOIN User_Profile U ON S.UserId = U.UserId
WHERE U.Email LIKE '%@uni.edu';

-- [QUERY 8: NON-TRIVIAL FILTER]
-- Finds high-achieving CS students (GPA >= 3.5)
SELECT Name, StudentId, GPA 
FROM Student 
WHERE Major = 'CS' AND GPA >= 3.5 
ORDER BY GPA DESC;