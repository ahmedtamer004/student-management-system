

-- Create tables------------------------------
--------------------------------------------
CREATE TABLE Location (
    LocationID INT PRIMARY KEY,
    HallName NVARCHAR(100) NOT NULL,
    Geofence NVARCHAR(MAX),
    WifiTag NVARCHAR(100)
);

CREATE TABLE Instructor (
    InstID INT PRIMARY KEY,
    InstructorName NVARCHAR(100),
    Addres NVARCHAR(255)
);

CREATE TABLE Student (
    StudentId INT PRIMARY KEY,
    BiometricId INT UNIQUE,
    Name NVARCHAR(100),
    Major NVARCHAR(100),
    GPA DECIMAL(3,2),
    Fingerprint VARBINARY(MAX)
);

CREATE TABLE Course (
    CourseID INT PRIMARY KEY,
    CourseCode NVARCHAR(20) UNIQUE NOT NULL,
    Title NVARCHAR(200),
    Credit INT,
    Semester NVARCHAR(20)
);

CREATE TABLE Biometric (
    BiometricId INT PRIMARY KEY,
    StudentId INT FOREIGN KEY REFERENCES Student(StudentId),
    RegistrationDate DATETIME DEFAULT GETDATE(),
    TemplateData VARBINARY(MAX)
);

CREATE TABLE Enrollment (
    EnrollmentID INT PRIMARY KEY,
    Semester NVARCHAR(20),
    Year INT,
    StudentId INT FOREIGN KEY REFERENCES Student(StudentId),
    CourseID INT FOREIGN KEY REFERENCES Course(CourseID)
);

CREATE TABLE BiometricDevice (
    DeviceID INT PRIMARY KEY,
    LocationID INT FOREIGN KEY REFERENCES Location(LocationID),
    DeviceType NVARCHAR(100)
);

CREATE TABLE AttendanceSession (
    SessionID INT PRIMARY KEY IDENTITY(1,1),
    StartTime DATETIME,
    EndTime DATETIME,
    QrToken NVARCHAR(MAX),
    CourseID INT FOREIGN KEY REFERENCES Course(CourseID),
    LocationID INT FOREIGN KEY REFERENCES Location(LocationID)
);

CREATE TABLE AttendanceRecord (
    RecordID INT PRIMARY KEY,
    Method NVARCHAR(50),
    Timestamp DATETIME,
    Status NVARCHAR(50),
    StudentId INT FOREIGN KEY REFERENCES Student(StudentId),
    SessionID INT FOREIGN KEY REFERENCES AttendanceSession(SessionID)
);

ALTER TABLE Student
ADD CONSTRAINT FK_Student_Biometric 
FOREIGN KEY (BiometricId) REFERENCES Biometric(BiometricId);
-----------
INSERT INTO Location (LocationID, HallName, Geofence, WifiTag) VALUES 
(990, 'Main Auditorium', '40.1,-74.1', 'WIFI_01'),
(991, 'Lecture Hall A', '40.2,-74.2', 'WIFI_02'),
(992, 'Science Lab 1', '40.3,-74.3', 'WIFI_03'),
(993, 'Computer Lab 2', '40.4,-74.4', 'WIFI_04'),
(994, 'Engineering Hall', '40.5,-74.5', 'WIFI_05'),
(995, 'Medical Wing', '40.6,-74.6', 'WIFI_06'),
(996, 'Art Studio', '40.7,-74.7', 'WIFI_07'),
(997, 'Library Room 4', '40.8,-74.8', 'WIFI_08'),
(998, 'Business Hall', '40.9,-74.9', 'WIFI_09'),
(999, 'Research Center', '41.0,-75.0', 'WIFI_10');


INSERT INTO Instructor (InstID, InstructorName, Addres) VALUES 
(770, 'Dr. Aris', '123 University Ave'),
(771, 'Prof. Bell', '456 College Street'),
(772, 'Dr. Cook', '789 Campus Road'),
(773, 'Prof. Dash', '101 Science Drive'),
(774, 'Dr. Evans', '202 Technology Lane'),
(775, 'Prof. Ford', '303 Innovation Way'),
(776, 'Dr. Gray', '404 Research Blvd'),
(777, 'Prof. Hill', '505 Discovery Ct'),
(778, 'Dr. Iris', '606 Learning St'),
(779, 'Prof. Jones', '707 Knowledge Ave');


INSERT INTO Student (StudentId, BiometricId, Name, Major, GPA) VALUES 
(220, NULL, 'Alice Johnson', 'Computer Science', 3.9),
(221, NULL, 'Bob Smith', 'Biology', 3.2),
(222, NULL, 'Charlie Brown', 'Mechanical Engineering', 3.5),
(223, NULL, 'Diana Prince', 'Art History', 3.8),
(224, NULL, 'Ethan Hunt', 'Physics', 3.1),
(225, NULL, 'Fiona Gallagher', 'Chemistry', 3.6),
(226, NULL, 'George Washington', 'Mathematics', 4.0),
(227, NULL, 'Hannah Montana', 'English Literature', 3.4),
(228, NULL, 'Ian Chen', 'Business Administration', 3.7),
(229, NULL, 'Julia Roberts', 'Psychology', 3.9);

INSERT INTO Biometric (BiometricId, StudentId, RegistrationDate, TemplateData) VALUES 
(800, 220, '2024-01-15 09:00:00', 0x01020304),
(801, 221, '2024-01-15 09:15:00', 0x02030405),
(802, 222, '2024-01-15 09:30:00', 0x03040506),
(803, 223, '2024-01-15 09:45:00', 0x04050607),
(804, 224, '2024-01-15 10:00:00', 0x05060708),
(805, 225, '2024-01-15 10:15:00', 0x06070809),
(806, 226, '2024-01-15 10:30:00', 0x0708090A),
(807, 227, '2024-01-15 10:45:00', 0x08090A0B),
(808, 228, '2024-01-15 11:00:00', 0x090A0B0C),
(809, 229, '2024-01-15 11:15:00', 0x0A0B0C0D);


UPDATE Student SET BiometricId = 800 WHERE StudentId = 220;
UPDATE Student SET BiometricId = 801 WHERE StudentId = 221;
UPDATE Student SET BiometricId = 802 WHERE StudentId = 222;
UPDATE Student SET BiometricId = 803 WHERE StudentId = 223;
UPDATE Student SET BiometricId = 804 WHERE StudentId = 224;
UPDATE Student SET BiometricId = 805 WHERE StudentId = 225;
UPDATE Student SET BiometricId = 806 WHERE StudentId = 226;
UPDATE Student SET BiometricId = 807 WHERE StudentId = 227;
UPDATE Student SET BiometricId = 808 WHERE StudentId = 228;
UPDATE Student SET BiometricId = 809 WHERE StudentId = 229;


INSERT INTO Course (CourseID, CourseCode, Title, Credit, Semester) VALUES 
(550, 'CS101', 'Introduction to Computer Science', 3, 'Fall'),
(551, 'CS201', 'Data Structures and Algorithms', 4, 'Spring'),
(552, 'CS301', 'Database Systems', 3, 'Fall'),
(553, 'BIO101', 'Introduction to Biology', 4, 'Fall'),
(554, 'BIO201', 'Cell Biology', 4, 'Spring'),
(555, 'MATH101', 'Calculus I', 4, 'Fall'),
(556, 'MATH201', 'Calculus II', 4, 'Spring'),
(557, 'PHY101', 'Physics I: Mechanics', 4, 'Fall'),
(558, 'PHY201', 'Physics II: Electricity & Magnetism', 4, 'Spring'),
(559, 'ART101', 'Fundamentals of Art', 3, 'Fall'),
(560, 'ENG101', 'English Composition', 3, 'Fall'),
(561, 'ENG201', 'World Literature', 3, 'Spring'),
(562, 'CHEM101', 'General Chemistry', 4, 'Fall'),
(563, 'BUS101', 'Introduction to Business', 3, 'Fall'),
(564, 'PSY101', 'Introduction to Psychology', 3, 'Spring');


INSERT INTO Enrollment (EnrollmentID, Semester, Year, StudentId, CourseID) VALUES 
(1001, 'Fall', 2024, 220, 550),
(1002, 'Fall', 2024, 220, 552),
(1003, 'Spring', 2024, 220, 551),
(1004, 'Fall', 2024, 221, 553),
(1005, 'Spring', 2024, 221, 554),
(1006, 'Fall', 2024, 222, 557),
(1007, 'Fall', 2024, 223, 559),
(1008, 'Fall', 2024, 224, 557),
(1009, 'Fall', 2024, 225, 562),
(1010, 'Fall', 2024, 226, 555),
(1011, 'Spring', 2024, 226, 556),
(1012, 'Fall', 2024, 227, 560),
(1013, 'Spring', 2024, 227, 561),
(1014, 'Fall', 2024, 228, 563),
(1015, 'Spring', 2024, 229, 564);


INSERT INTO BiometricDevice (DeviceID, LocationID, DeviceType) VALUES 
(700, 990, 'Fingerprint Scanner'),
(701, 991, 'Facial Recognition'),
(702, 992, 'Fingerprint Scanner'),
(703, 993, 'RFID Reader'),
(704, 994, 'Facial Recognition'),
(705, 995, 'Fingerprint Scanner'),
(706, 996, 'RFID Reader'),
(707, 997, 'Facial Recognition'),
(708, 998, 'Fingerprint Scanner'),
(709, 999, 'RFID Reader');


INSERT INTO AttendanceSession (StartTime, EndTime, QrToken, CourseID, LocationID) VALUES 
('2024-03-20 09:00:00', '2024-03-20 10:30:00', 'QR_CS101_0320', 550, 993),
('2024-03-20 11:00:00', '2024-03-20 12:30:00', 'QR_BIO101_0320', 553, 992),
('2024-03-20 13:00:00', '2024-03-20 14:30:00', 'QR_PHY101_0320', 557, 994),
('2024-03-21 09:00:00', '2024-03-21 10:30:00', 'QR_ART101_0321', 559, 996),
('2024-03-21 11:00:00', '2024-03-21 12:30:00', 'QR_CHEM101_0321', 562, 995),
('2024-03-21 14:00:00', '2024-03-21 15:30:00', 'QR_ENG101_0321', 560, 997),
('2024-03-22 10:00:00', '2024-03-22 11:30:00', 'QR_MATH101_0322', 555, 991),
('2024-03-22 13:00:00', '2024-03-22 14:30:00', 'QR_BUS101_0322', 563, 998);


INSERT INTO AttendanceRecord (RecordID, Method, Timestamp, Status, StudentId, SessionID) VALUES 
(5001, 'Biometric', '2024-03-20 08:55:00', 'Present', 220, 1),
(5002, 'QR Code', '2024-03-20 08:58:00', 'Present', 221, 1),
(5003, 'Biometric', '2024-03-20 09:02:00', 'Late', 222, 1),
(5004, 'QR Code', '2024-03-20 10:45:00', 'Present', 221, 2),
(5005, 'Biometric', '2024-03-20 10:50:00', 'Present', 223, 2),
(5006, 'Biometric', '2024-03-20 12:55:00', 'Present', 224, 3),
(5007, 'QR Code', '2024-03-20 13:05:00', 'Late', 225, 3),
(5008, 'Biometric', '2024-03-21 08:58:00', 'Present', 223, 4),
(5009, 'Biometric', '2024-03-21 10:55:00', 'Present', 225, 5),
(5010, 'QR Code', '2024-03-21 11:02:00', 'Late', 226, 5),
(5011, 'Biometric', '2024-03-21 13:58:00', 'Present', 227, 6),
(5012, 'QR Code', '2024-03-21 14:05:00', 'Late', 228, 6),
(5013, 'Biometric', '2024-03-22 09:55:00', 'Present', 226, 7),
(5014, 'QR Code', '2024-03-22 10:10:00', 'Late', 229, 7),
(5015, 'Biometric', '2024-03-22 12:58:00', 'Present', 228, 8);
