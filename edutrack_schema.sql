/* EDUTRACK - PART 1: SCHEMA DEFINITION (DDL)
   This file creates the database structure and relationships.
*/

CREATE DATABASE EduTrack;
GO
USE EduTrack;

-- Create Identity & Department Tables
CREATE TABLE User_Profile (
    UserId INT PRIMARY KEY,
    Email VARCHAR(100) UNIQUE NOT NULL,
    [Password] VARCHAR(100) NOT NULL,
    [Role] VARCHAR(20) CHECK ([Role] IN ('Student', 'Faculty', 'IT', 'Admin'))
);

CREATE TABLE Department (
    DepartmentID INT PRIMARY KEY,
    [name] VARCHAR(100) NOT NULL,
    EmploymentStatus VARCHAR(50)
);

CREATE TABLE Location (
    LocationID INT PRIMARY KEY,
    HallName VARCHAR(100) NOT NULL,
    Geofence VARCHAR(255),
    WifiTag VARCHAR(100)
);

-- Create Profile Tables
CREATE TABLE Student (
    StudentId INT PRIMARY KEY,
    UserId INT UNIQUE, 
    [Name] VARCHAR(100) NOT NULL,
    Major VARCHAR(50),
    GPA FLOAT CHECK (GPA BETWEEN 0 AND 4.0),
    Fingerprint VARCHAR(255),
    FOREIGN KEY (UserId) REFERENCES User_Profile(UserId)
);

CREATE TABLE Instructor (
    InstructorID INT PRIMARY KEY,
    UserId INT UNIQUE,
    [Name] VARCHAR(100) NOT NULL,
    [Address] VARCHAR(255),
    DepartmentID INT,
    FOREIGN KEY (UserId) REFERENCES User_Profile(UserId),
    FOREIGN KEY (DepartmentID) REFERENCES Department(DepartmentID)
);

CREATE TABLE Course (
    CourseID INT PRIMARY KEY,
    Title VARCHAR(100) NOT NULL,
    CourseCode VARCHAR(20) UNIQUE NOT NULL,
    CreditHour INT,
    Semester VARCHAR(20),
    DepartmentID INT,
    FOREIGN KEY (DepartmentID) REFERENCES Department(DepartmentID)
);

CREATE TABLE AttendanceSession (
    SessionID INT PRIMARY KEY,
    CourseID INT,
    InstructorID INT,
    LocationID INT,
    StartTime DATETIME,
    EndTime DATETIME,
    QRToken VARCHAR(255),
    FOREIGN KEY (CourseID) REFERENCES Course(CourseID),
    FOREIGN KEY (InstructorID) REFERENCES Instructor(InstructorID),
    FOREIGN KEY (LocationID) REFERENCES Location(LocationID)
);

CREATE TABLE AttendanceRecord (
    RecordID INT PRIMARY KEY,
    SessionID INT,
    StudentID INT,
    Method VARCHAR(20) CHECK (Method IN ('QR', 'Fingerprint', 'Manual')),
    [TimeStamp] DATETIME DEFAULT GETDATE(),
    [Status] VARCHAR(15) CHECK ([Status] IN ('Present', 'Absent', 'Late')),
    FOREIGN KEY (SessionID) REFERENCES AttendanceSession(SessionID),
    FOREIGN KEY (StudentID) REFERENCES Student(StudentId)
);
-- 1. INSERT SAMPLE DATA
-- Inserting basic records to make the queries work
INSERT INTO Department (DepartmentID, name, EmploymentStatus) 
VALUES (1, 'Computer Science', 'Active');

INSERT INTO Location (LocationID, HallName, Geofence, WifiTag) 
VALUES (1, 'Grand Hall A', '30.0, 31.0', 'WIFI_CS_01');

INSERT INTO User_Profile (UserId, Email, Password, [Role]) 
VALUES (101, 'belal@uni.edu', 'pass123', 'Student'), 
       (102, 'tamer@uni.edu', 'pass456', 'Student'), 
       (201, 'dr_ahmed@uni.edu', 'sec456', 'Faculty');

INSERT INTO Student (StudentId, UserId, Name, Major, GPA) 
VALUES (23101061, 101, 'Belal Mohamed', 'CS', 3.8), 
       (23101116, 102, 'Ahmed Tamer', 'CS', 3.2);

INSERT INTO Instructor (InstructorID, UserId, Name, DepartmentID) 
VALUES (501, 201, 'Dr. Ahmed', 1);

INSERT INTO Course (CourseID, Title, CourseCode, CreditHour, DepartmentID) 
VALUES (10, 'Database Systems', 'CS301', 3, 1);

INSERT INTO AttendanceSession (SessionID, CourseID, InstructorID, LocationID, StartTime, EndTime, QRToken)
VALUES (5001, 10, 501, 1, '2023-10-01 09:00', '2023-10-01 11:00', 'QR_ABC');

INSERT INTO AttendanceRecord (RecordID, SessionID, StudentID, Method, [Status]) 
VALUES (1, 5001, 23101061, 'QR', 'Present'), 
       (2, 5001, 23101116, 'Manual', 'Late');
