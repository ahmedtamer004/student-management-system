-- 1. AGGREGATE: Total Students per Major
SELECT Major, COUNT(StudentId) AS TotalStudents
FROM Student
GROUP BY Major
ORDER BY TotalStudents DESC;  -- Added ORDER BY to see largest major first


SELECT Major, 
       ROUND(AVG(GPA), 2) AS AverageGPA,  
       COUNT(*) AS StudentCount
FROM Student
GROUP BY Major
HAVING AVG(GPA) > 3.5
ORDER BY AverageGPA DESC;


SELECT Name, 
       GPA,
       RANK() OVER (ORDER BY GPA DESC) AS RankPosition  -- Added ranking
FROM Student
WHERE GPA > (SELECT AVG(GPA) FROM Student)
ORDER BY GPA DESC;


SELECT HallName
FROM Location L
WHERE NOT EXISTS (
    SELECT 1 
    FROM AttendanceSession A 
    WHERE A.LocationID = L.LocationID
);


SELECT 
    S.Name AS StudentName, 
    C.Title AS CourseTitle, 
    AR.Status, 
    AR.Timestamp,
    CONVERT(VARCHAR, AR.Timestamp, 120) AS FormattedTime  -- Added formatting
FROM AttendanceRecord AR
JOIN Student S ON AR.StudentId = S.StudentId
JOIN AttendanceSession ASess ON AR.SessionID = ASess.SessionID
JOIN Course C ON ASess.CourseID = C.CourseID
ORDER BY AR.Timestamp DESC;


SELECT DISTINCT  
    BD.DeviceID, 
    BD.DeviceType, 
    L.HallName, 
    C.Title AS CourseName
FROM BiometricDevice BD
JOIN Location L ON BD.LocationID = L.LocationID
JOIN AttendanceSession ASess ON ASess.LocationID = L.LocationID
JOIN Course C ON ASess.CourseID = C.CourseID
ORDER BY L.HallName, BD.DeviceType;


SELECT S.Name, 
       S.StudentId, 
       B.BiometricId, 
       CONVERT(VARCHAR, B.RegistrationDate, 107) AS RegistrationDate,
       DATEDIFF(day, B.RegistrationDate, GETDATE()) AS DaysSinceRegistration
FROM Student S
INNER JOIN Biometric B ON S.BiometricId = B.BiometricId
ORDER BY B.RegistrationDate DESC;


SELECT C.CourseCode,
       C.Title, 
       COUNT(E.StudentId) AS EnrollmentCount,
       C.Credit,
       CASE 
           WHEN COUNT(E.StudentId) > 30 THEN 'Overcrowded'
           WHEN COUNT(E.StudentId) > 20 THEN 'Full'
           WHEN COUNT(E.StudentId) > 10 THEN 'Moderate'
           ELSE 'Available'
       END AS CapacityStatus
FROM Course C
LEFT JOIN Enrollment E ON C.CourseID = E.CourseID
GROUP BY C.CourseCode, C.Title, C.Credit
ORDER BY EnrollmentCount DESC;