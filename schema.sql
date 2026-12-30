/* =====================================================================
   Student Attendance Tracker
   SQL Server (SSMS) back-end + MS Access front-end
   Author : Dilbar Hussain (BS Computer Science, AIOU)

   Run order: schema.sql -> sample-data.sql -> queries.sql
   ===================================================================== */

IF DB_ID('AttendanceDB') IS NULL
    CREATE DATABASE AttendanceDB;
GO
USE AttendanceDB;
GO

CREATE TABLE Students (
    StudentID   INT IDENTITY(1,1) PRIMARY KEY,
    RegNo       NVARCHAR(30) NOT NULL UNIQUE,     -- e.g. 0000809618
    FullName    NVARCHAR(100) NOT NULL,
    Programme   NVARCHAR(50) NOT NULL DEFAULT 'BS Computer Science',
    Semester    INT NOT NULL CHECK (Semester BETWEEN 1 AND 8),
    Section     NVARCHAR(10) NOT NULL DEFAULT 'E'
);

CREATE TABLE Courses (
    CourseID   INT IDENTITY(1,1) PRIMARY KEY,
    CourseCode NVARCHAR(20) NOT NULL UNIQUE,      -- e.g. CS5502
    CourseName NVARCHAR(120) NOT NULL,
    CreditHrs  INT NOT NULL CHECK (CreditHrs BETWEEN 1 AND 4)
);

-- Which students are enrolled in which courses
CREATE TABLE Enrollments (
    StudentID INT NOT NULL REFERENCES Students(StudentID) ON DELETE CASCADE,
    CourseID  INT NOT NULL REFERENCES Courses(CourseID)  ON DELETE CASCADE,
    PRIMARY KEY (StudentID, CourseID)
);

CREATE TABLE Attendance (
    AttendanceID INT IDENTITY(1,1) PRIMARY KEY,
    StudentID    INT NOT NULL REFERENCES Students(StudentID),
    CourseID     INT NOT NULL REFERENCES Courses(CourseID),
    ClassDate    DATE NOT NULL,
    Status       NVARCHAR(10) NOT NULL
                 CHECK (Status IN ('Present', 'Absent', 'Late', 'Leave')),
    -- one attendance record per student per course per day
    UNIQUE (StudentID, CourseID, ClassDate)
);
GO

/* ---------------------------------------------------------------------
   View: attendance percentage per student per course
   'Late' counts as present; 'Leave' is excluded from the total.
   --------------------------------------------------------------------- */
CREATE VIEW vw_AttendancePercentage AS
SELECT  s.StudentID, s.RegNo, s.FullName,
        c.CourseCode, c.CourseName,
        COUNT(*) AS ClassesHeld,
        SUM(CASE WHEN a.Status IN ('Present','Late') THEN 1 ELSE 0 END)
            AS ClassesAttended,
        CAST(100.0 * SUM(CASE WHEN a.Status IN ('Present','Late')
                              THEN 1 ELSE 0 END)
             / NULLIF(SUM(CASE WHEN a.Status <> 'Leave'
                               THEN 1 ELSE 0 END), 0)
             AS DECIMAL(5,1)) AS AttendancePct
FROM    Attendance a
JOIN    Students s ON s.StudentID = a.StudentID
JOIN    Courses  c ON c.CourseID  = a.CourseID
GROUP BY s.StudentID, s.RegNo, s.FullName, c.CourseCode, c.CourseName;
GO

/* ---------------------------------------------------------------------
   Procedure: mark attendance for one student (insert or update)
   --------------------------------------------------------------------- */
CREATE PROCEDURE sp_MarkAttendance
    @StudentID INT,
    @CourseID  INT,
    @ClassDate DATE,
    @Status    NVARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM Attendance
               WHERE StudentID = @StudentID
                 AND CourseID  = @CourseID
                 AND ClassDate = @ClassDate)
        UPDATE Attendance SET Status = @Status
        WHERE StudentID = @StudentID AND CourseID = @CourseID
          AND ClassDate = @ClassDate;
    ELSE
        INSERT INTO Attendance (StudentID, CourseID, ClassDate, Status)
        VALUES (@StudentID, @CourseID, @ClassDate, @Status);
END;
GO

/* ---------------------------------------------------------------------
   Procedure: students below a required attendance percentage
   (useful for exam-eligibility / shortage lists)
   --------------------------------------------------------------------- */
CREATE PROCEDURE sp_ShortageList
    @MinPct DECIMAL(5,1) = 75.0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT RegNo, FullName, CourseCode, CourseName,
           ClassesHeld, ClassesAttended, AttendancePct
    FROM vw_AttendancePercentage
    WHERE AttendancePct < @MinPct
    ORDER BY AttendancePct;
END;
GO
