/* Student Attendance Tracker - sample data (run after schema.sql) */
USE AttendanceDB;
GO

INSERT INTO Students (RegNo, FullName, Programme, Semester, Section) VALUES
('0000809618', 'Dilbar Hussain', 'BS Computer Science', 5, 'E'),
('0000809619', 'Ayesha Khan',    'BS Computer Science', 5, 'E'),
('0000809620', 'Ali Raza',       'BS Computer Science', 5, 'E'),
('0000809621', 'Fatima Noor',    'BS Computer Science', 5, 'E'),
('0000809622', 'Usman Tariq',    'BS Computer Science', 5, 'E');

INSERT INTO Courses (CourseCode, CourseName, CreditHrs) VALUES
('CS5502', 'Operating Systems',              3),
('CS5503', 'HCI & Computer Graphics',        3),
('CS5504', 'Computer Architecture',          3),
('CS5512', 'Cyber Security',                 3),
('CS5515', 'Cloud Computing',                3);

-- Every student enrolled in every course (sample class)
INSERT INTO Enrollments (StudentID, CourseID)
SELECT s.StudentID, c.CourseID FROM Students s CROSS JOIN Courses c;
GO

-- Four weeks of Operating Systems classes (Mon/Wed), sample pattern
INSERT INTO Attendance (StudentID, CourseID, ClassDate, Status) VALUES
-- Dilbar: present in all
(1, 1, '2026-01-05', 'Present'), (1, 1, '2026-01-07', 'Present'),
(1, 1, '2026-01-12', 'Present'), (1, 1, '2026-01-14', 'Late'),
(1, 1, '2026-01-19', 'Present'), (1, 1, '2026-01-21', 'Present'),
(1, 1, '2026-01-26', 'Present'), (1, 1, '2026-01-28', 'Present'),
-- Ayesha: one absence
(2, 1, '2026-01-05', 'Present'), (2, 1, '2026-01-07', 'Present'),
(2, 1, '2026-01-12', 'Absent'),  (2, 1, '2026-01-14', 'Present'),
(2, 1, '2026-01-19', 'Present'), (2, 1, '2026-01-21', 'Present'),
(2, 1, '2026-01-26', 'Present'), (2, 1, '2026-01-28', 'Present'),
-- Ali: three absences (shortage case)
(3, 1, '2026-01-05', 'Absent'),  (3, 1, '2026-01-07', 'Present'),
(3, 1, '2026-01-12', 'Absent'),  (3, 1, '2026-01-14', 'Present'),
(3, 1, '2026-01-19', 'Absent'),  (3, 1, '2026-01-21', 'Present'),
(3, 1, '2026-01-26', 'Present'), (3, 1, '2026-01-28', 'Late'),
-- Fatima: one approved leave
(4, 1, '2026-01-05', 'Present'), (4, 1, '2026-01-07', 'Present'),
(4, 1, '2026-01-12', 'Present'), (4, 1, '2026-01-14', 'Leave'),
(4, 1, '2026-01-19', 'Present'), (4, 1, '2026-01-21', 'Present'),
(4, 1, '2026-01-26', 'Present'), (4, 1, '2026-01-28', 'Present'),
-- Usman: two absences
(5, 1, '2026-01-05', 'Present'), (5, 1, '2026-01-07', 'Absent'),
(5, 1, '2026-01-12', 'Present'), (5, 1, '2026-01-14', 'Present'),
(5, 1, '2026-01-19', 'Present'), (5, 1, '2026-01-21', 'Absent'),
(5, 1, '2026-01-26', 'Present'), (5, 1, '2026-01-28', 'Present');
GO

-- Mark one record through the procedure (insert-or-update demo)
EXEC sp_MarkAttendance @StudentID = 1, @CourseID = 2,
     @ClassDate = '2026-01-06', @Status = 'Present';
GO
