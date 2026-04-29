-- ============================================================
--  STUDENT MANAGEMENT SYSTEM — MySQL
--  A complete relational database project covering:
--  DDL, DML, JOINs, aggregates, GROUP BY, ORDER BY, and more.
-- ============================================================


-- ─────────────────────────────────────────────────────────────
-- SECTION 1 — DATABASE SETUP
-- ─────────────────────────────────────────────────────────────

-- Drop and recreate the database for a clean slate
DROP DATABASE IF EXISTS student_management;
CREATE DATABASE student_management
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE student_management;


-- ─────────────────────────────────────────────────────────────
-- SECTION 2 — TABLE DEFINITIONS
-- Each table includes primary keys, constraints, and comments.
-- ─────────────────────────────────────────────────────────────

-- ── 2.1  Teachers ──────────────────────────────────────────
-- Stores teacher profiles. Created first because Courses
-- references it via a foreign key.
CREATE TABLE Teachers (
    teacher_id    INT           NOT NULL AUTO_INCREMENT,
    first_name    VARCHAR(50)   NOT NULL,
    last_name     VARCHAR(50)   NOT NULL,
    email         VARCHAR(100)  NOT NULL,
    department    VARCHAR(80)   NOT NULL,
    hire_date     DATE          NOT NULL,
    salary        DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    PRIMARY KEY (teacher_id),
    CONSTRAINT uq_teacher_email UNIQUE (email)
);

-- ── 2.2  Students ──────────────────────────────────────────
-- Core entity: every enrolled student lives here.
CREATE TABLE Students (
    student_id    INT          NOT NULL AUTO_INCREMENT,
    first_name    VARCHAR(50)  NOT NULL,
    last_name     VARCHAR(50)  NOT NULL,
    email         VARCHAR(100) NOT NULL,
    date_of_birth DATE         NOT NULL,
    gender        ENUM('M','F','Other') NOT NULL,
    phone         VARCHAR(15)  NULL,
    address       TEXT         NULL,
    enrollment_date DATE       NOT NULL DEFAULT (CURRENT_DATE),
    PRIMARY KEY (student_id),
    CONSTRAINT uq_student_email UNIQUE (email)
);

-- ── 2.3  Courses ───────────────────────────────────────────
-- Academic courses, each assigned to one teacher.
CREATE TABLE Courses (
    course_id     INT           NOT NULL AUTO_INCREMENT,
    course_code   VARCHAR(10)   NOT NULL,
    course_name   VARCHAR(100)  NOT NULL,
    credits       TINYINT       NOT NULL DEFAULT 3,
    max_capacity  INT           NOT NULL DEFAULT 30,
    teacher_id    INT           NOT NULL,
    PRIMARY KEY (course_id),
    CONSTRAINT uq_course_code UNIQUE (course_code),
    CONSTRAINT fk_course_teacher
        FOREIGN KEY (teacher_id) REFERENCES Teachers (teacher_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- ── 2.4  Enrollments ───────────────────────────────────────
-- Junction table linking Students ↔ Courses (many-to-many).
-- Also records the grade once the course is completed.
CREATE TABLE Enrollments (
    enrollment_id   INT         NOT NULL AUTO_INCREMENT,
    student_id      INT         NOT NULL,
    course_id       INT         NOT NULL,
    enrolled_on     DATE        NOT NULL DEFAULT (CURRENT_DATE),
    grade           CHAR(2)     NULL,           -- e.g. A, B+, C
    status          ENUM('Active','Completed','Dropped')
                                NOT NULL DEFAULT 'Active',
    PRIMARY KEY (enrollment_id),
    -- A student can only be enrolled in the same course once
    CONSTRAINT uq_enrollment UNIQUE (student_id, course_id),
    CONSTRAINT fk_enroll_student
        FOREIGN KEY (student_id) REFERENCES Students (student_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_enroll_course
        FOREIGN KEY (course_id) REFERENCES Courses (course_id)
        ON DELETE CASCADE ON UPDATE CASCADE
);


-- ─────────────────────────────────────────────────────────────
-- SECTION 3 — SAMPLE DATA
-- ─────────────────────────────────────────────────────────────

-- ── 3.1  Insert Teachers (12 records) ──────────────────────
INSERT INTO Teachers (first_name, last_name, email, department, hire_date, salary) VALUES
('Alan',    'Turing',     'a.turing@school.edu',    'Computer Science', '2015-08-01', 85000.00),
('Marie',   'Curie',      'm.curie@school.edu',     'Physics',          '2016-01-15', 90000.00),
('Richard', 'Feynman',    'r.feynman@school.edu',   'Physics',          '2014-07-20', 92000.00),
('Ada',     'Lovelace',   'a.lovelace@school.edu',  'Mathematics',      '2018-03-10', 78000.00),
('Carl',    'Sagan',      'c.sagan@school.edu',     'Astronomy',        '2013-09-05', 88000.00),
('Grace',   'Hopper',     'g.hopper@school.edu',    'Computer Science', '2017-06-12', 83000.00),
('Nikola',  'Tesla',      'n.tesla@school.edu',     'Electrical Eng.',  '2019-02-28', 80000.00),
('Albert',  'Einstein',   'a.einstein@school.edu',  'Physics',          '2012-11-01', 95000.00),
('Charles', 'Darwin',     'c.darwin@school.edu',    'Biology',          '2015-04-22', 76000.00),
('Emmy',    'Noether',    'e.noether@school.edu',   'Mathematics',      '2020-08-15', 74000.00),
('Stephen', 'Hawking',    's.hawking@school.edu',   'Cosmology',        '2011-05-30', 98000.00),
('Rosalind','Franklin',   'r.franklin@school.edu',  'Chemistry',        '2018-10-07', 79000.00);

-- ── 3.2  Insert Students (15 records) ──────────────────────
INSERT INTO Students (first_name, last_name, email, date_of_birth, gender, phone, address, enrollment_date) VALUES
('James',   'Anderson',  'james.a@student.edu',   '2001-03-14', 'M',     '9876543210', '12 Oak St, Delhi',      '2022-07-01'),
('Priya',   'Sharma',    'priya.s@student.edu',   '2000-11-22', 'F',     '9123456780', '45 Maple Ave, Mumbai',  '2021-07-01'),
('Lucas',   'Martin',    'lucas.m@student.edu',   '2002-06-05', 'M',     '9988776655', '7 Pine Rd, Pune',       '2023-01-15'),
('Aisha',   'Khan',      'aisha.k@student.edu',   '1999-08-17', 'F',     '9001122334', '22 Elm St, Hyderabad',  '2020-07-01'),
('Rohan',   'Mehta',     'rohan.m@student.edu',   '2001-12-30', 'M',     '9871234560', '3 Cedar Ln, Bangalore', '2022-01-10'),
('Sofia',   'Rossi',     'sofia.r@student.edu',   '2000-04-18', 'F',     '9765432100', '88 Birch Blvd, Chennai','2021-07-01'),
('David',   'Lee',       'david.l@student.edu',   '2003-09-09', 'M',     '9654321098', '55 Walnut Dr, Kolkata', '2024-01-05'),
('Neha',    'Patel',     'neha.p@student.edu',    '2001-07-25', 'F',     '9543210987', '19 Spruce Ct, Jaipur',  '2022-07-01'),
('Carlos',  'Gomez',     'carlos.g@student.edu',  '1998-02-11', 'M',     '9432109876', '67 Fir Way, Surat',     '2019-07-01'),
('Mei',     'Zhang',     'mei.z@student.edu',     '2002-10-03', 'F',     '9321098765', '30 Ash Pl, Lucknow',    '2023-07-01'),
('Arjun',   'Singh',     'arjun.s@student.edu',   '2000-05-28', 'M',     '9210987654', '14 Poplar Rd, Nagpur',  '2021-01-12'),
('Emma',    'Wilson',    'emma.w@student.edu',     '2001-01-15', 'F',     '9109876543', '99 Bamboo St, Indore',  '2022-07-01'),
('Raj',     'Gupta',     'raj.g@student.edu',     '1997-06-19', 'M',     NULL,         '5 Lotus Ave, Bhopal',   '2018-07-01'),
('Fatima',  'Noor',      'fatima.n@student.edu',  '2002-03-07', 'F',     '9008765432', '77 Rose Ln, Patna',     '2023-01-15'),
('Oliver',  'Brown',     'oliver.b@student.edu',  '2003-11-21', 'M',     '9007654321', '8 Jasmine Rd, Ranchi',  '2024-07-01');

-- ── 3.3  Insert Courses (10 records) ───────────────────────
INSERT INTO Courses (course_code, course_name, credits, max_capacity, teacher_id) VALUES
('CS101',  'Introduction to Programming',      3, 40, 1),
('PH201',  'Classical Mechanics',              4, 35, 3),
('MA101',  'Calculus I',                       4, 50, 4),
('CS301',  'Data Structures & Algorithms',     3, 30, 6),
('AS101',  'Introduction to Astronomy',        3, 25, 5),
('EE201',  'Circuit Theory',                   4, 30, 7),
('BI101',  'Fundamentals of Biology',          3, 45, 9),
('MA201',  'Linear Algebra',                   3, 35, 10),
('CH101',  'Organic Chemistry',                4, 30, 12),
('PH301',  'Quantum Mechanics',                4, 20, 8);

-- ── 3.4  Insert Enrollments (30 records) ───────────────────
INSERT INTO Enrollments (student_id, course_id, enrolled_on, grade, status) VALUES
-- CS101 — 7 students
(1,  1, '2022-07-05', 'A',  'Completed'),
(2,  1, '2021-07-05', 'B+', 'Completed'),
(5,  1, '2022-07-05', 'A-', 'Completed'),
(8,  1, '2022-07-05', 'B',  'Completed'),
(11, 1, '2021-01-15', 'A+', 'Completed'),
(12, 1, '2022-07-05', 'C+', 'Completed'),
(15, 1, '2024-07-10', NULL, 'Active'),

-- MA101 — 6 students
(1,  3, '2022-07-05', 'B+', 'Completed'),
(3,  3, '2023-01-20', 'A',  'Completed'),
(6,  3, '2021-07-05', 'A-', 'Completed'),
(9,  3, '2019-07-05', 'B',  'Completed'),
(10, 3, '2023-07-05', NULL, 'Active'),
(13, 3, '2018-07-05', 'A+', 'Completed'),

-- CS301 — 5 students
(1,  4, '2022-07-05', NULL, 'Active'),
(5,  4, '2022-07-05', NULL, 'Active'),
(7,  4, '2024-01-10', NULL, 'Active'),
(11, 4, '2021-01-15', 'A',  'Completed'),
(12, 4, '2022-07-05', 'B-', 'Completed'),

-- PH201 — 4 students
(2,  2, '2021-07-05', 'A',  'Completed'),
(4,  2, '2020-07-05', 'B+', 'Completed'),
(6,  2, '2021-07-05', 'A-', 'Completed'),
(9,  2, '2019-07-05', 'B',  'Completed'),

-- AS101 — 3 students
(5,  5, '2022-07-05', 'A+', 'Completed'),
(10, 5, '2023-07-05', NULL, 'Active'),
(14, 5, '2023-01-20', 'B',  'Completed'),

-- PH301 — 3 students
(4,  10, '2020-07-05', 'A-', 'Completed'),
(6,  10, '2021-07-05', 'B',  'Completed'),
(13, 10, '2018-07-05', 'A',  'Completed'),

-- CH101, EE201, BI101, MA201 — remaining enrollments
(8,  9, '2022-07-05', 'B+', 'Completed'),  -- CH101
(3,  6, '2023-01-20', NULL, 'Active'),     -- EE201
(7,  7, '2024-01-10', NULL, 'Active');     -- BI101


-- ─────────────────────────────────────────────────────────────
-- SECTION 4 — QUERIES
-- ─────────────────────────────────────────────────────────────

-- ── Q1  All students with their enrolled courses ────────────
-- Uses INNER JOIN across three tables to pair each student
-- with every course they are currently or have been enrolled in.
SELECT
    CONCAT(s.first_name, ' ', s.last_name) AS student_name,
    s.email                                AS student_email,
    c.course_code,
    c.course_name,
    e.status,
    e.grade
FROM Enrollments e
INNER JOIN Students s ON s.student_id = e.student_id
INNER JOIN Courses  c ON c.course_id  = e.course_id
ORDER BY student_name, c.course_code;


-- ── Q2  Students older than 22 years ───────────────────────
-- TIMESTAMPDIFF computes exact age in years from date_of_birth.
SELECT
    student_id,
    CONCAT(first_name, ' ', last_name) AS full_name,
    date_of_birth,
    TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) AS age_years
FROM Students
WHERE TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) > 22
ORDER BY age_years DESC;


-- ── Q3  Number of students enrolled per course ─────────────
-- Aggregate query: COUNT tells us how popular each course is.
SELECT
    c.course_code,
    c.course_name,
    COUNT(e.student_id)  AS total_enrolled,
    c.max_capacity,
    ROUND(COUNT(e.student_id) / c.max_capacity * 100, 1)
                         AS fill_percentage
FROM Courses c
LEFT JOIN Enrollments e ON e.course_id = c.course_id
GROUP BY c.course_id, c.course_code, c.course_name, c.max_capacity
ORDER BY total_enrolled DESC;


-- ── Q4  Update student details ──────────────────────────────
-- Safely update only the target row using the primary key.
-- Example: update phone and address for student_id = 3.
UPDATE Students
SET
    phone   = '9111222333',
    address = '20 New Colony, Pune'
WHERE student_id = 3;

-- Verify the change:
SELECT student_id, first_name, last_name, phone, address
FROM Students
WHERE student_id = 3;


-- ── Q5  Safe deletion of a record ──────────────────────────
-- Step 1: drop the enrollment first (or rely on ON DELETE CASCADE).
-- Here we explicitly drop the enrollment before removing the student,
-- then restore it — demonstrated as an illustration.

-- Delete a specific enrollment (student 15 from CS101):
DELETE FROM Enrollments
WHERE student_id = 15 AND course_id = 1;

-- Confirm the enrollment is gone:
SELECT * FROM Enrollments WHERE student_id = 15 AND course_id = 1;


-- ── Q6  Full student-course-teacher report (multi-JOIN) ────
-- INNER JOIN across all four tables in one query.
SELECT
    CONCAT(s.first_name, ' ', s.last_name)  AS student,
    c.course_name,
    c.course_code,
    CONCAT(t.first_name, ' ', t.last_name)  AS teacher,
    t.department,
    e.status,
    COALESCE(e.grade, '—')                  AS grade
FROM Enrollments e
INNER JOIN Students s ON s.student_id = e.student_id
INNER JOIN Courses  c ON c.course_id  = e.course_id
INNER JOIN Teachers t ON t.teacher_id = c.teacher_id
ORDER BY c.course_name, student;


-- ── Q7  Average salary per department ──────────────────────
-- Aggregate (AVG) combined with GROUP BY across the Teachers table.
SELECT
    department,
    COUNT(*)                          AS num_teachers,
    FORMAT(AVG(salary), 2)            AS avg_salary,
    FORMAT(MIN(salary), 2)            AS min_salary,
    FORMAT(MAX(salary), 2)            AS max_salary
FROM Teachers
GROUP BY department
ORDER BY avg_salary DESC;


-- ── Q8  Completion rate per course ─────────────────────────
-- Conditional aggregation using SUM + CASE to count statuses.
SELECT
    c.course_code,
    c.course_name,
    COUNT(*)                                                   AS total_enrollments,
    SUM(CASE WHEN e.status = 'Completed' THEN 1 ELSE 0 END)   AS completed,
    SUM(CASE WHEN e.status = 'Active'    THEN 1 ELSE 0 END)   AS active,
    SUM(CASE WHEN e.status = 'Dropped'  THEN 1 ELSE 0 END)    AS dropped,
    ROUND(
        SUM(CASE WHEN e.status = 'Completed' THEN 1 ELSE 0 END)
        / COUNT(*) * 100, 1
    )                                                          AS completion_pct
FROM Courses c
INNER JOIN Enrollments e ON e.course_id = c.course_id
GROUP BY c.course_id, c.course_code, c.course_name
ORDER BY completion_pct DESC;


-- ─────────────────────────────────────────────────────────────
-- SECTION 5 — BONUS QUERIES
-- ─────────────────────────────────────────────────────────────

-- ── BONUS 1  Top 3 courses with the most students ──────────
-- Uses GROUP BY + ORDER BY + LIMIT to produce the ranking.
SELECT
    c.course_code,
    c.course_name,
    CONCAT(t.first_name, ' ', t.last_name) AS instructor,
    COUNT(e.student_id)                    AS enrolled_students,
    c.max_capacity
FROM Courses c
INNER JOIN Enrollments e ON e.course_id  = c.course_id
INNER JOIN Teachers    t ON t.teacher_id = c.teacher_id
GROUP BY c.course_id, c.course_code, c.course_name,
         t.first_name, t.last_name, c.max_capacity
ORDER BY enrolled_students DESC
LIMIT 3;


-- ── BONUS 2  Students enrolled in more than one course ─────
-- HAVING filters groups after aggregation — students with ≥ 2.
SELECT
    s.student_id,
    CONCAT(s.first_name, ' ', s.last_name) AS student_name,
    COUNT(e.course_id)                      AS courses_enrolled
FROM Students s
INNER JOIN Enrollments e ON e.student_id = s.student_id
GROUP BY s.student_id, s.first_name, s.last_name
HAVING courses_enrolled > 1
ORDER BY courses_enrolled DESC;


-- ── BONUS 3  Grade distribution across all completed courses
-- Shows how many students earned each grade.
SELECT
    grade,
    COUNT(*) AS num_students
FROM Enrollments
WHERE status = 'Completed'
  AND grade IS NOT NULL
GROUP BY grade
ORDER BY
    FIELD(grade, 'A+','A','A-','B+','B','B-','C+','C','C-','D','F');


-- ── BONUS 4  Teacher workload (number of courses taught) ───
-- Combines LEFT JOIN + GROUP BY so teachers with no courses appear too.
SELECT
    CONCAT(t.first_name, ' ', t.last_name) AS teacher_name,
    t.department,
    COUNT(c.course_id)                      AS courses_assigned,
    COALESCE(SUM(sub.enrolled), 0)          AS total_students_taught
FROM Teachers t
LEFT JOIN Courses c ON c.teacher_id = t.teacher_id
LEFT JOIN (
    SELECT course_id, COUNT(*) AS enrolled
    FROM Enrollments
    GROUP BY course_id
) sub ON sub.course_id = c.course_id
GROUP BY t.teacher_id, t.first_name, t.last_name, t.department
ORDER BY total_students_taught DESC;


-- ── BONUS 5  Students who have never enrolled in any course
-- Uses LEFT JOIN + IS NULL (anti-join pattern).
SELECT
    s.student_id,
    CONCAT(s.first_name, ' ', s.last_name) AS student_name,
    s.email,
    s.enrollment_date
FROM Students s
LEFT JOIN Enrollments e ON e.student_id = s.student_id
WHERE e.enrollment_id IS NULL;


-- ─────────────────────────────────────────────────────────────
-- END OF SCRIPT
-- ─────────────────────────────────────────────────────────────
