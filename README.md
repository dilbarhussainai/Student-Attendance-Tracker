# Student Attendance Tracker

![SQL Server](https://img.shields.io/badge/SQL%20Server-T--SQL-red)
![MS Access](https://img.shields.io/badge/MS%20Access-Front--End-orange)
![Type](https://img.shields.io/badge/Type-Academic%20Project-green)

A student attendance system with a **SQL Server (SSMS)** database back-end and a **Microsoft Access** front-end connected through linked tables (ODBC) — attendance percentage, absentee and shortage reporting included.

> Academic project (Semester 2), BS Computer Science at Allama Iqbal Open University.

## Features

- Students, courses, enrollments and daily attendance with full integrity constraints
- One attendance record per student/course/day, enforced by `UNIQUE (StudentID, CourseID, ClassDate)`
- Status values Present / Absent / Late / Leave, enforced by a `CHECK` constraint
- View `vw_AttendancePercentage` — attended vs held classes per student and course; *Late* counts as present, *Leave* is excluded
- Stored procedure `sp_MarkAttendance` — insert-or-update marking, so re-marking the same day corrects the record instead of duplicating it
- Stored procedure `sp_ShortageList` — students below a required percentage (default 75%) for exam-eligibility checks
- Reporting queries: percentage, absentees, monthly report, shortage list
- MS Access front-end over ODBC linked tables (forms for marking attendance, shortage and monthly reports)

## Tech Used

- Microsoft SQL Server (T-SQL) + SQL Server Management Studio (SSMS)
- Microsoft Access (front-end, linked tables via ODBC)

## How to Run

```bash
git clone https://github.com/dilbarhussainai/Student-Attendance-Tracker.git
cd Student-Attendance-Tracker
```

Open the scripts in SSMS and run them **in this order**:

1. `schema.sql` — tables, constraints, percentage view, procedures
2. `sample-data.sql` — sample students, courses, enrollments, attendance
3. `queries.sql` — percentage, absentees, monthly report, shortage list

The Access front-end is then created by following the steps below. No `.accdb` file is shipped, because it must be linked to *your* SQL Server instance.

## Project Structure

```
Student-Attendance-Tracker/
├── schema.sql        # Tables, constraints, percentage view, procedures
├── sample-data.sql   # Sample students, courses, enrollments, attendance
├── queries.sql       # Percentage, absentees, monthly report, shortage list
├── README.md
└── .gitignore
```

## Database Design

- **Students** — registration number (unique), name, programme, semester, section
- **Courses** — course code (unique), name, credit hours
- **Enrollments** — many-to-many link between students and courses
- **Attendance** — one row per student/course/day; status Present / Absent / Late / Leave

## Connecting MS Access as the Front-End

1. Create the database first: run `schema.sql` and `sample-data.sql` in SSMS so `AttendanceDB` exists on your SQL Server.
2. Open MS Access → **Blank database** → name it `AttendanceTracker.accdb`.
3. Go to **External Data → New Data Source → From Database → SQL Server**.
4. Choose **Link to the data source by creating a linked table** (linking keeps data in SQL Server; importing would copy it).
5. In the ODBC dialog, create/select a data source pointing to your SQL Server instance and the `AttendanceDB` database (Windows authentication is fine for a local instance).
6. Select the tables `Students`, `Courses`, `Enrollments`, `Attendance` (and the view `vw_AttendancePercentage`) and click OK. They appear in Access with a globe/link icon.
7. Build the front-end on the linked tables:
   - **Form** `frmMarkAttendance` on `Attendance` with combo boxes for student/course (row source = linked `Students`/`Courses`) and a status drop-down (Present/Absent/Late/Leave)
   - **Form** `frmStudents` for viewing/editing student records
   - **Report** `rptShortage` based on `vw_AttendancePercentage` filtered to `AttendancePct < 75`
   - **Report** `rptMonthly` grouped by student and month
8. Because the tables are linked, anything typed in Access is saved directly in SQL Server, and SSMS queries see it immediately.

## Concepts Demonstrated

- Relational design with primary/foreign keys and unique constraints
- Views and stored procedures in T-SQL
- Aggregate reporting (percentage, monthly counts, shortage list)
- Client–server architecture: Access front-end + SQL Server back-end over ODBC linked tables

## Author

**Dilbar Hussain** — BS Computer Science, Allama Iqbal Open University

- GitHub: [@dilbarhussainai](https://github.com/dilbarhussainai)
- LinkedIn: [Dilbar Hussain](https://www.linkedin.com/in/dilbar-hussain-4004bb3a7)
