/* Student Attendance Tracker - reporting queries (run after sample-data.sql) */
USE AttendanceDB;
GO

-- 1. Attendance percentage of every student in every course
SELECT RegNo, FullName, CourseCode, ClassesHeld, ClassesAttended,
       AttendancePct
FROM vw_AttendancePercentage
ORDER BY CourseCode, AttendancePct DESC;

-- 2. Absentees on a given date
SELECT s.RegNo, s.FullName, c.CourseCode, a.ClassDate
FROM Attendance a
JOIN Students s ON s.StudentID = a.StudentID
JOIN Courses  c ON c.CourseID  = a.CourseID
WHERE a.Status = 'Absent' AND a.ClassDate = '2026-01-12'
ORDER BY s.FullName;

-- 3. Monthly report: present/absent/late/leave counts per student
SELECT s.FullName,
       YEAR(a.ClassDate)  AS [Year],
       MONTH(a.ClassDate) AS [Month],
       SUM(CASE WHEN a.Status = 'Present' THEN 1 ELSE 0 END) AS Present,
       SUM(CASE WHEN a.Status = 'Absent'  THEN 1 ELSE 0 END) AS Absent,
       SUM(CASE WHEN a.Status = 'Late'    THEN 1 ELSE 0 END) AS Late,
       SUM(CASE WHEN a.Status = 'Leave'   THEN 1 ELSE 0 END) AS [Leave]
FROM Attendance a
JOIN Students s ON s.StudentID = a.StudentID
GROUP BY s.FullName, YEAR(a.ClassDate), MONTH(a.ClassDate)
ORDER BY s.FullName, [Year], [Month];

-- 4. Shortage list: below 75% attendance (exam eligibility check)
EXEC sp_ShortageList @MinPct = 75.0;

-- 5. Class strength per course (enrollments)
SELECT c.CourseCode, c.CourseName, COUNT(e.StudentID) AS StudentsEnrolled
FROM Courses c
LEFT JOIN Enrollments e ON e.CourseID = c.CourseID
GROUP BY c.CourseCode, c.CourseName
ORDER BY c.CourseCode;

-- 6. One student's complete record
SELECT c.CourseCode, a.ClassDate, a.Status
FROM Attendance a
JOIN Courses c ON c.CourseID = a.CourseID
WHERE a.StudentID = 1
ORDER BY a.ClassDate;
