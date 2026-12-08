-- ==============================================
-- student information and result management project 
-- ===============================================
CREATE DATABASE student_result_management;
USE student_result_management;
-- =====================================================
-- part 1 create tables and inserting records
-- =====================================================
-- 1. DEPARTMENTS TABLE
CREATE TABLE departments (
    dept_id INT AUTO_INCREMENT PRIMARY KEY,
    dept_name VARCHAR(100) NOT NULL UNIQUE,
    dept_code VARCHAR(10) NOT NULL UNIQUE
);
-- 2. COURSES TABLE
CREATE TABLE courses (
    course_id INT AUTO_INCREMENT PRIMARY KEY,
    dept_id INT NOT NULL,
    course_name VARCHAR(100) NOT NULL,
    course_code VARCHAR(15) NOT NULL UNIQUE,
    duration_years TINYINT NOT NULL,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);
-- 3. SEMESTERS TABLE
CREATE TABLE semesters (
    semester_id INT AUTO_INCREMENT PRIMARY KEY,
    semester_number TINYINT NOT NULL,
    academic_year VARCHAR(9) NOT NULL,
    UNIQUE (semester_number, academic_year)
);
-- 4. STUDENTS TABLE
CREATE TABLE students (
    student_id INT AUTO_INCREMENT PRIMARY KEY,
    dept_id INT NOT NULL,
    course_id INT NOT NULL,
    roll_no VARCHAR(20) NOT NULL UNIQUE,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50),
    gender VARCHAR(15),
    date_of_birth DATE,
    admission_year YEAR NOT NULL,
    year TINYINT NOT NULL,
    section VARCHAR(5),
    email VARCHAR(120) UNIQUE,
    phone VARCHAR(15),
    student_status ENUM('ACTIVE','INACTIVE','GRADUATED')
        DEFAULT 'ACTIVE',
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id),
    INDEX idx_students_dept_year (dept_id, year),
    INDEX idx_students_dept_year_section (dept_id, year, section)
);
-- 5. SUBJECTS TABLE
CREATE TABLE subjects (
    subject_id INT AUTO_INCREMENT PRIMARY KEY,
    course_id INT NOT NULL,
    subject_code VARCHAR(20) NOT NULL UNIQUE,
    subject_name VARCHAR(100) NOT NULL,
    semester_number TINYINT NOT NULL,
    credits DECIMAL(3,1) NOT NULL DEFAULT 3.0,
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);
-- 6. EXAMS TABLE
CREATE TABLE exams (
    exam_id INT AUTO_INCREMENT PRIMARY KEY,
    course_id INT NOT NULL,
    semester_id INT NOT NULL,
    exam_name VARCHAR(100) NOT NULL,
    exam_type ENUM('INTERNAL','EXTERNAL','REGULAR','SUPPLEMENTARY')
        NOT NULL DEFAULT 'REGULAR',
    exam_date DATE,
    result_published BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (course_id) REFERENCES courses(course_id),
    FOREIGN KEY (semester_id) REFERENCES semesters(semester_id)
);
-- 7. FACULTY TABLE
CREATE TABLE faculty (
    faculty_id INT AUTO_INCREMENT PRIMARY KEY,
    dept_id INT NOT NULL,
    faculty_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    phone VARCHAR(15),
    designation VARCHAR(50),
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);
-- 8. GRADE_SCALE TABLE
CREATE TABLE grade_scale (
    grade_id INT AUTO_INCREMENT PRIMARY KEY,
    grade_name VARCHAR(5) NOT NULL UNIQUE,
    minimum_marks DECIMAL(5,2) NOT NULL,
    maximum_marks DECIMAL(5,2) NOT NULL,
    grade_point DECIMAL(3,1) NOT NULL,
    result_status ENUM('PASS','FAIL') NOT NULL,
    CHECK (minimum_marks <= maximum_marks),
    CHECK (minimum_marks >= 0 AND maximum_marks <= 100)
);
-- 9. MARKS TABLE
CREATE TABLE marks (
    mark_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    subject_id INT NOT NULL,
    exam_id INT NOT NULL,
    internal_marks DECIMAL(5,2) NOT NULL,
    external_marks DECIMAL(5,2) NOT NULL,

    total_marks DECIMAL(6,2)
        GENERATED ALWAYS AS (internal_marks + external_marks) STORED,

    letter_grade VARCHAR(5),
    grade_point DECIMAL(3,1),
    result_status ENUM('PASS','FAIL'),

    entry_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id),
    FOREIGN KEY (exam_id) REFERENCES exams(exam_id),

    UNIQUE (student_id, subject_id, exam_id),

    INDEX idx_marks_student_subject (student_id, subject_id),
    INDEX idx_marks_exam_subject (exam_id, subject_id)
);
-- 10. ATTENDANCE TABLE
CREATE TABLE attendance (
    attendance_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    subject_id INT NOT NULL,
    semester_id INT NOT NULL,
    total_classes INT NOT NULL,
    attended_classes INT NOT NULL,

    attendance_percentage DECIMAL(5,2)
        GENERATED ALWAYS AS (
            CASE
                WHEN total_classes = 0 THEN 0
                ELSE (attended_classes / total_classes) * 100
            END
        ) STORED,

    attendance_date DATE,

    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id),
    FOREIGN KEY (semester_id) REFERENCES semesters(semester_id),

    UNIQUE (student_id, subject_id, semester_id),

    CHECK (total_classes >= 0),
    CHECK (attended_classes >= 0),
    CHECK (attended_classes <= total_classes),

    INDEX idx_attendance_student_subject (student_id, subject_id)
);
-- =====================================================
-- PART 2: SUPPORTING TABLES FOR ORIGINAL FEATURES
-- These tables support the original tables without changing them.
-- =====================================================
-- EXAM_ENTRIES TABLE
CREATE TABLE exam_entries (
    entry_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    exam_id INT NOT NULL,
    entry_status ENUM('APPROVED','BLOCKED','CONDONED') DEFAULT 'APPROVED',
    approval_reason VARCHAR(255),

    UNIQUE (student_id, exam_id),

    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (exam_id) REFERENCES exams(exam_id)
);
-- MARKS_AUDIT TABLE
CREATE TABLE marks_audit (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    mark_id INT NOT NULL,
    old_internal_marks DECIMAL(5,2),
    new_internal_marks DECIMAL(5,2),
    old_external_marks DECIMAL(5,2),
    new_external_marks DECIMAL(5,2),
    changed_by INT,
    change_reason VARCHAR(255),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (mark_id) REFERENCES marks(mark_id),
    FOREIGN KEY (changed_by) REFERENCES faculty(faculty_id)
);
-- REVALUATIONS TABLE
CREATE TABLE revaluations (
    revaluation_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    subject_id INT NOT NULL,
    exam_id INT NOT NULL,
    request_date DATE NOT NULL,
    status ENUM('PENDING','APPROVED','REJECTED','COMPLETED') DEFAULT 'PENDING',
    old_total DECIMAL(5,2),
    revised_total DECIMAL(5,2),
    outcome_notes VARCHAR(255),

    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id),
    FOREIGN KEY (exam_id) REFERENCES exams(exam_id),

    INDEX idx_revaluations_status (status)
);
-- BACKLOGS TABLE
CREATE TABLE backlogs (
    backlog_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    subject_id INT NOT NULL,
    exam_id INT NOT NULL,
    backlog_status ENUM('PENDING','CLEARED') DEFAULT 'PENDING',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    cleared_exam_id INT,
    UNIQUE (student_id, subject_id, exam_id),
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id),
    FOREIGN KEY (exam_id) REFERENCES exams(exam_id),
    FOREIGN KEY (cleared_exam_id) REFERENCES exams(exam_id)
);
-- FEE_PAYMENTS TABLE
CREATE TABLE fee_payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    payment_date DATE NOT NULL,
    fee_type VARCHAR(50) NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_status ENUM('PAID','PENDING','FAILED') DEFAULT 'PENDING',
    payment_reference VARCHAR(50) UNIQUE,

    FOREIGN KEY (student_id) REFERENCES students(student_id)
);
-- RESULT_PUBLICATIONS TABLE
CREATE TABLE result_publications (
    publication_id INT AUTO_INCREMENT PRIMARY KEY,
    exam_id INT NOT NULL,
    dept_id INT NOT NULL,
    published_by INT,
    published_at DATETIME,
    publication_status ENUM('DRAFT','PUBLISHED') DEFAULT 'DRAFT',

    UNIQUE (exam_id, dept_id),

    FOREIGN KEY (exam_id) REFERENCES exams(exam_id),
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id),
    FOREIGN KEY (published_by) REFERENCES faculty(faculty_id)
);
-- CORRECTION_REQUESTS TABLE
CREATE TABLE correction_requests (
    correction_id INT AUTO_INCREMENT PRIMARY KEY,
    mark_id INT NOT NULL,
    requested_by INT NOT NULL,
    approved_by INT,
    request_reason VARCHAR(255) NOT NULL,
    request_status ENUM('PENDING','APPROVED','REJECTED') DEFAULT 'PENDING',
    requested_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    approved_at DATETIME,

    FOREIGN KEY (mark_id) REFERENCES marks(mark_id),
    FOREIGN KEY (requested_by) REFERENCES faculty(faculty_id),
    FOREIGN KEY (approved_by) REFERENCES faculty(faculty_id)
);
-- RESULT_ERROR_LOG TABLE
CREATE TABLE result_error_log (
    error_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT,
    exam_id INT,
    error_message VARCHAR(500) NOT NULL,
    logged_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (exam_id) REFERENCES exams(exam_id)
);
-- =====================================================
-- PART 3: SAMPLE DATA FOR ORIGINAL TABLES
-- Original sample records are preserved unchanged.
-- =====================================================
-- DEPARTMENTS SAMPLE RECORDS
INSERT INTO departments (dept_name, dept_code) VALUES
('Computer Science and Engineering','CSE'),
('Information Technology','IT'),
('Electronics and Communication Engineering','ECE'),
('Electrical and Electronics Engineering','EEE'),
('Mechanical Engineering','MECH'),
('Civil Engineering','CIVIL'),
('Artificial Intelligence and Data Science','AIDS'),
('Cyber Security','CYBER'),
('Computer Science and Business Systems','CSBS'),
('Biotechnology','BIO');
-- COURSES SAMPLE RECORDS
INSERT INTO courses
(dept_id, course_name, course_code, duration_years)
VALUES
(1,'B.Tech Computer Science and Engineering','BTECH-CSE',4),
(2,'B.Tech Information Technology','BTECH-IT',4),
(3,'B.Tech Electronics and Communication','BTECH-ECE',4),
(4,'B.Tech Electrical and Electronics','BTECH-EEE',4),
(5,'B.Tech Mechanical Engineering','BTECH-MECH',4),
(6,'B.Tech Civil Engineering','BTECH-CIVIL',4),
(7,'B.Tech Artificial Intelligence and Data Science','BTECH-AIDS',4),
(8,'B.Tech Cyber Security','BTECH-CYBER',4),
(9,'B.Tech Computer Science and Business Systems','BTECH-CSBS',4),
(10,'B.Tech Biotechnology','BTECH-BIO',4);
-- SEMESTERS SAMPLE RECORDS
INSERT INTO semesters (semester_number, academic_year) VALUES
(1,'2025-2026'),
(2,'2025-2026'),
(3,'2025-2026'),
(4,'2025-2026'),
(5,'2025-2026'),
(6,'2025-2026'),
(7,'2025-2026'),
(8,'2025-2026'),
(1,'2026-2027'),
(2,'2026-2027');
-- STUDENTS SAMPLE RECORDS
INSERT ignore students
(dept_id, course_id, roll_no, first_name, last_name,
 gender, date_of_birth, admission_year, year,
 section, email, phone, student_status)
VALUES
(1,1,'CSE2025001','Aarav','Kumar','Male','2007-01-15',2025,1,'A','aarav.kumar@example.com','9000000001','ACTIVE'),
(2,2,'IT2025002','Diya','Sharma','Female','2006-05-20',2025,1,'A','diya.sharma@example.com','9000000002','ACTIVE'),
(3,3,'ECE2025003','Arjun','Reddy','Male','2006-08-11',2025,1,'A','arjun.reddy@example.com','9000000003','ACTIVE'),
(4,4,'EEE2025004','Ananya','Rao','Female','2006-03-09',2025,1,'B','ananya.rao@example.com','9000000004','ACTIVE'),
(5,5,'MECH2025005','Rohan','Patel','Male','2006-11-27',2025,1,'A','rohan.patel@example.com','9000000005','ACTIVE'),
(6,6,'CIVIL2025006','Meera','Das','Female','2006-07-04',2025,1,'A','meera.das@example.com','9000000006','ACTIVE'),
(7,7,'AIDS2025007','Ishaan','Verma','Male','2007-02-18',2025,1,'A','ishaan.verma@example.com','9000000007','ACTIVE'),
(8,8,'CYBER2025008','Sana','Khan','Female','2006-09-22',2025,1,'B','sana.khan@example.com','9000000008','ACTIVE'),
(9,9,'CSBS2025009','Kabir','Singh','Male','2006-04-13',2025,1,'A','kabir.singh@example.com','9000000009','ACTIVE'),
(10,10,'BIO2025010','Ira','Nair','Female','2006-12-01',2025,1,'A','ira.nair@example.com','9000000010','ACTIVE'),
(1,1,'CSE2025011','Vikram','Menon','Male','2006-06-12',2025,1,'A','vikram.menon@example.com','9000000011','ACTIVE'),
(1,1,'CSE2025012','Neha','Gupta','Female','2006-10-05',2025,1,'A','neha.gupta@example.com','9000000012','ACTIVE'),
(1,1,'CSE2025013','Karthik','Iyer','Male','2007-03-21',2025,1,'B','karthik.iyer@example.com','9000000013','ACTIVE'),
(1,1,'CSE2025014','Pooja','Desai','Female','2006-11-14',2025,1,'B','pooja.desai@example.com','9000000014','ACTIVE'),
(1,1,'CSE2025015','Siddharth','Joshi','Male','2006-08-30',2025,1,'A','siddharth.joshi@example.com','9000000015','ACTIVE');
-- SUBJECTS SAMPLE RECORDS
INSERT ignore subjects
(course_id, subject_code, subject_name, semester_number, credits)
VALUES
(1,'CSE101','Programming in C',1,4.0),
(2,'IT101','Fundamentals of Information Technology',1,4.0),
(3,'ECE101','Basic Electronics',1,4.0),
(4,'EEE101','Electrical Circuits',1,4.0),
(5,'MECH101','Engineering Mechanics',1,4.0),
(6,'CIVIL101','Engineering Drawing',1,4.0),
(7,'AIDS101','Introduction to Artificial Intelligence',1,4.0),
(8,'CYBER101','Cyber Security Fundamentals',1,4.0),
(9,'CSBS101','Business Communication',1,4.0),
(10,'BIO101','Introduction to Biotechnology',1,4.0),
(1,'CSE102','Discrete Mathematics',1,4.0),
(1,'CSE201','Data Structures',2,4.0),
(1,'CSE202','Database Management Systems',2,4.0),
(1,'CSE301','Operating Systems',3,4.0);
SELECT
    subject_id,
    subject_code,
    subject_name,
    semester_number,
    credits
FROM subjects;
-- FACULTY SAMPLE RECORDS
INSERT INTO faculty
(dept_id, faculty_name, email, phone, designation)
VALUES
(1,'Dr. Ravi Kumar','ravi.kumar@college.edu','9110000001','Professor'),
(2,'Dr. Priya Sharma','priya.sharma@college.edu','9110000002','Associate Professor'),
(3,'Mr. Suresh Reddy','suresh.reddy@college.edu','9110000003','Assistant Professor'),
(4,'Mrs. Lakshmi Rao','lakshmi.rao@college.edu','9110000004','Assistant Professor'),
(5,'Mr. Kiran Patel','kiran.patel@college.edu','9110000005','Professor'),
(6,'Dr. Meena Das','meena.das@college.edu','9110000006','Associate Professor'),
(7,'Dr. Anil Verma','anil.verma@college.edu','9110000007','Professor'),
(8,'Mrs. Sana Khan','sana.khan@college.edu','9110000008','Assistant Professor'),
(9,'Mr. Vikram Singh','vikram.singh@college.edu','9110000009','Associate Professor'),
(10,'Dr. Nisha Nair','nisha.nair@college.edu','9110000010','Professor');
 EXAMS SAMPLE RECORDS
INSERT ignore exams
(course_id, semester_id, exam_name, exam_type, exam_date, result_published)
VALUES
(1,1,'C Programming Semester Examination','REGULAR','2026-01-10',FALSE),
(2,1,'IT Fundamentals Semester Examination','REGULAR','2026-01-11',FALSE),
(3,1,'Basic Electronics Semester Examination','REGULAR','2026-01-12',FALSE),
(4,1,'Electrical Circuits Semester Examination','REGULAR','2026-01-13',FALSE),
(5,1,'Engineering Mechanics Semester Examination','REGULAR','2026-01-14',FALSE),
(6,1,'Engineering Drawing Semester Examination','REGULAR','2026-01-15',FALSE),
(7,1,'Artificial Intelligence Semester Examination','REGULAR','2026-01-16',FALSE),
(8,1,'Cyber Security Semester Examination','REGULAR','2026-01-17',FALSE),
(9,1,'Business Communication Semester Examination','REGULAR','2026-01-18',FALSE),
(10,1,'Biotechnology Semester Examination','REGULAR','2026-01-19',FALSE),
(1,2,'CSE Semester 2 Regular Examination','REGULAR','2026-06-15',FALSE),
(1,3,'CSE Semester 3 Regular Examination','REGULAR','2026-12-15',FALSE);
-- GRADE_SCALE SAMPLE RECORDS
INSERT INTO grade_scale
(grade_name, minimum_marks, maximum_marks, grade_point, result_status)
VALUES
('O',95,100,10.0,'PASS'),
('A+',90,94.99,9.5,'PASS'),
('A',85,89.99,9.0,'PASS'),
('B+',80,84.99,8.0,'PASS'),
('B',75,79.99,7.0,'PASS'),
('C+',70,74.99,6.0,'PASS'),
('C',60,69.99,5.0,'PASS'),
('D+',50,59.99,4.0,'PASS'),
('D',40,49.99,3.0,'PASS'),
('F',0,39.99,0.0,'FAIL');
-- ATTENDANCE SAMPLE RECORDS
INSERT ignore attendance
(student_id, subject_id, semester_id,
 total_classes, attended_classes, attendance_date)
VALUES
(1,1,1,100,90,'2026-01-05'),
(2,2,1,100,85,'2026-01-05'),
(3,3,1,100,80,'2026-01-05'),
(4,4,1,100,70,'2026-01-05'),
(5,5,1,100,95,'2026-01-05'),
(6,6,1,100,75,'2026-01-05'),
(7,7,1,100,88,'2026-01-05'),
(8,8,1,100,65,'2026-01-05'),
(9,9,1,100,92,'2026-01-05'),
(10,10,1,100,78,'2026-01-05'),
(11,1,1,100,88,'2026-01-05'),
(12,1,1,100,70,'2026-01-05'),
(13,1,1,100,82,'2026-01-05'),
(14,1,1,100,68,'2026-01-05'),
(15,1,1,100,91,'2026-01-05'),
(1,12,2,100,92,'2026-06-05'),
(1,14,3,100,95,'2026-12-05'),
(11,12,2,100,85,'2026-06-05'),
(11,14,3,100,90,'2026-12-05');
-- MARKS SAMPLE RECORDS
INSERT IGNORE INTO marks (
    student_id, subject_id, exam_id, internal_marks, external_marks, letter_grade, grade_point, result_status
) VALUES 
(1,1,1,28,65,'A+',9.3,'pass'),
(2,2,2,25,60,'A',8.5,'pass'),
(3,3,3,26,58,'A',8.5,'pass'),
(4,4,4,20,35,'C',5.5,'pass'),
(5,5,5,29,66,'A+',9.5,'pass'),
(6,6,6,24,50,'B+',7.4,'pass'),
(7,7,7,27,64,'A+',9.1,'pass'),
(8,8,8,18,20,'F',3.8,'fail'),
(9,9,9,28,62,'A+',9.0,'pass'),
(10,10,10,25,55,'A',8.0,'pass'),
(11,1,1,24,52,'B+',7.6,'pass'),
(12,1,1,27,63,'A',9.0,'pass'),
(13,1,1,15,20,'D',3.5,'pass'),
(14,1,1,14,22,'D',3.6,'pass'),
(15,1,1,28,35,'D',3.5,'pass'),
(11,12,11,26,58,'C',5.8,'pass'),
-- Sem 2: Total 84
(11,14,12,28,65,'C+',6.5,'pass');

I-- Sem 3: Total 93
-- =====================================================
-- PART 4: SAMPLE DATA FOR SUPPORTING TABLES
-- Supporting records are aligned with the original IDs and data.
-- =====================================================
-- EXAM_ENTRIES SAMPLE RECORDS
INSERT ignore exam_entries
(student_id, exam_id, entry_status, approval_reason) VALUES
(1,1,'APPROVED','Attendance is 90 percent'),
(2,2,'APPROVED','Attendance is 85 percent'),
(3,3,'APPROVED','Attendance is 80 percent'),
(4,4,'BLOCKED','Attendance is below 75 percent'),
(5,5,'APPROVED','Attendance is 95 percent'),
(6,6,'APPROVED','Attendance is 75 percent'),
(7,7,'APPROVED','Attendance is 88 percent'),
(8,8,'BLOCKED','Attendance is below 75 percent'),
(9,9,'APPROVED','Attendance is 92 percent'),
(10,10,'APPROVED','Attendance is 78 percent'),
(11,1,'APPROVED','Attendance is 88 percent'),
(12,1,'BLOCKED','Attendance is below 75 percent'),
(13,1,'APPROVED','Attendance is 82 percent'),
(14,1,'BLOCKED','Attendance is below 75 percent'),
(15,1,'APPROVED','Attendance is 91 percent');
-- BACKLOGS SAMPLE RECORDS
INSERT ignore backlogs
(student_id, subject_id, exam_id, backlog_status) VALUES
(8,8,8,'PENDING'),
(13,1,1,'PENDING'),
(14,1,1,'PENDING');
-- REVALUATIONS SAMPLE RECORDS
INSERT INTO revaluations
(student_id, subject_id, exam_id, request_date, status,
 old_total, revised_total, outcome_notes) VALUES
(3,3,3,'2026-01-20','PENDING',84,NULL,
 'Revaluation request submitted');
-- FEE_PAYMENTS SAMPLE RECORDS
INSERT INTO fee_payments
(student_id, payment_date, fee_type, amount, payment_status,
 payment_reference) VALUES
(1,'2025-01-05','Tuition Fee',25000,'PAID','FEE-1001'),
(2,'2025-01-05','Tuition Fee',25000,'PAID','FEE-1002'),
(3,'2025-01-06','Tuition Fee',25000,'PENDING','FEE-1003'),
(4,'2025-01-06','Tuition Fee',25000,'PAID','FEE-1004');
-- RESULT_PUBLICATIONS SAMPLE RECORDS
INSERT INTO result_publications
(exam_id, dept_id, published_by, published_at, publication_status) VALUES
(1,1,1,'2026-01-20 10:00:00','PUBLISHED'),
(2,2,2,'2026-01-20 10:30:00','PUBLISHED');
-- =====================================================
-- PART 5: VERIFY DATABASE AND SAMPLE DATA
-- =====================================================
SHOW TABLES;
select * from departments;
select * from courses;
select * from semesters;     
select * from students;
select * from subjects;
select * from exams;
select* from faculty;
select * from grade_scale;
select* from marks;
select * from attendance;

select * from exam_entries;
select * from marks_audit;
select * from revaluations;
select* from backlogs;
select * from fee_payments;
SELECT * FROM result_publications;
select * from correction_requests;
select * from result_error_log;

SELECT student_id, roll_no, first_name, dept_id FROM students;

=========================================
-- creating functions
==========================================
-- fn_grade(marks)
delimiter //
create function fn_grade(students_marks int)
returns varchar(10)
deterministic
begin
declare students_grade varchar(10);
if students_marks >=95 then
set students_grade = 'O';
elseif students_marks >=90 then
set students_marks = 'A+';
elseif students_marks >=85 then
set students_marks = 'A';
elseif students_marks >=80 then
set students_marks = 'B+';
elseif students_marks >=75 then
set students_marks = 'B';
elseif students_marks >=70 then
set students_marks = 'C+';
elseif students_marks >=60 then
set students_marks = 'c';
elseif students_marks >=50 then
set students_marks = 'D+';
elseif students_marks >=40 then
set students_marks = 'D';
elseif students_marks >=0 then
set students_marks = 'f';
end if;
return students_grade;
end  //
delimiter ;

select fn_grade(95);

-- ===============================
-- creating function of fn_gpa(student_id,semester)
-- ===================================
delimiter //
create function fn_gpa(students_student_id int,students_semesters int)
returns decimal(5,2)
not deterministic
reads sql data
begin
declare students_gpa decimal(5,2);
select 
sum(gs.grade_point*s.credits)/sum(s.credits)
into students_gpa
from marks m
join subjects s
on m.subject_id = s.subject_id
join grade_scale gs
ON (m.internal_marks + m.external_marks)
        BETWEEN gs.minimum_marks AND gs.maximum_marks
where m.student_id = students_student_id
and s.semester_number = students_semesters;
return students_gpa;
end //
delimiter ;
select fn_gpa(2,1);
DROP FUNCTION IF EXISTS fn_gpa;
-- ===================================
triggers according to the project
-- ====================================
delimiter //
create trigger trg_before_insert_marks
before insert on marks
for each row
begin
if new.internal_marks < 0
or new.internal_marks > 30
or new.external_marks < 0
or new.external_marks > 70 then
signal sqlstate '45000'
set message_text = 'Invalid marks! Internal must be 0-30 and external must be 0-70';
end if;
end //
delimiter ;
USE student_result_management;

SHOW CREATE TRIGGER trg_before_insert_marks;
SELECT mark_id, student_id, subject_id, exam_id,
       internal_marks, external_marks, total_marks
FROM marks
ORDER BY mark_id;
START TRANSACTION;

INSERT INTO marks
(student_id, subject_id, exam_id, internal_marks, external_marks)
VALUES
(1, 1, 1, 35, 60);

ROLLBACK;
-- ==================================================
-- updates--trg_before_update_marks
-- ==================================================
DROP TRIGGER IF EXISTS trg_before_update_marks;
delimiter //
create trigger trg_before_update_marks
before update on marks
for each row
begin
if new.internal_marks < 0
or new.internal_marks > 30
or new.external_marks < 0
or new.external_marks > 70 then
signal sqlstate '45000'
set message_text = 'invalid marks! cannot update marks outside allowed range';
end if;
end //
delimiter ;
-- out put---
UPDATE marks
SET internal_marks = 35
WHERE mark_id = 1;
UPDATE marks
SET internal_marks = 25
WHERE mark_id = 1;
SELECT
    m.mark_id,
    m.exam_id,
    e.result_published
FROM marks m
JOIN exams e ON m.exam_id = e.exam_id
WHERE m.mark_id = 1;
SELECT * FROM correction_requests;
SELECT *
FROM marks
WHERE mark_id = 26;
UPDATE marks
SET external_marks = 56
WHERE mark_id = 26;
SELECT
    mark_id,
    student_id,
    internal_marks,
    external_marks,
    total_marks,
    letter_grade,
    result_status
FROM marks
WHERE mark_id = 26;
SELECT *
FROM marks_audit
WHERE mark_id = 26;
SELECT *
FROM correction_requests
WHERE mark_id = 26;
-- ==============================================
-- After update logs marks_audit
-- ==============================================
delimiter //
create trigger trg_after_update_marks_audit
after update on marks
for each row
begin
    if not (old.internal_marks <=> new.internal_marks)
       OR NOT (old.external_marks <=> new.external_marks) then
        insert into marks_audit
        (
            mark_id,
            old_internal_marks,
            new_internal_marks,
            old_external_marks,
            new_external_marks,
            change_reason
        )
        values
        (old.mark_id,
            old.internal_marks,
            new.internal_marks,
            old.external_marks,
            new.external_marks,
            'Marks corrected');
    end if;
end //
delimiter ;
select*from marks_audit where mark_id = 2;
-- =============================================================================
-- before insert on exam_entries blocks students with attendance below 75 percent
-- =============================================================================
DROP TRIGGER IF EXISTS trg_before_insert_exam_entries;
delimiter //
create trigger trg_before_insert_exam_entries
before insert on exam_entries
for each row
begin
declare students_attendance decimal(5,2);
select avg(a.attendance_percentage)
into students_attendance
from attendance a
where student_id = new.student_id;
if students_attendance is null or students_attendance < 75 then
signal sqlstate '45000'
set message_text = 'exam entry is blocked minimum attendance must require 75';
end if;
end //
delimiter ;
-- out put--
SELECT
    student_id,
    AVG(attendance_percentage) AS avg_attendance
FROM attendance
GROUP BY student_id;
INSERT INTO exam_entries
(student_id, exam_id, status)
VALUES
(4, 1, 'APPROVED');
INSERT INTO exam_entries
(student_id, exam_id, entry_status)
VALUES
(4, 1, 'APPROVED');
INSERT INTO exam_entries
(student_id, exam_id, entry_status)
VALUES
(1, 1, 'APPROVED');
-- ====================================================
-- after update on marks (revaluation) stores old and new marks
-- =====================================================
DROP TRIGGER IF EXISTS trg_after_update_marks_revalution;
delimiter //
create trigger trg_after_update_marks_revalution
after update on marks
for each row
begin
if not (old.internal_marks <=> new.internal_marks)
or not (old.external_marks <=> new.external_marks) then
update revaluations
set 
old_total = old.total_marks,
revised_total = new.total_marks,
status = 'COMPLETED',
outcome_notes = concat(
'revaluation completed, old.total:',
old.total_marks,
',revised total:',
new.total_marks
)
where student_id = new.student_id
and subject_id = new.subject_id
and exam_id = new.exam_id
and status = 'APPROVED';
end if;
end //
delimiter ;
-- output--
INSERT INTO revaluations (student_id, subject_id, exam_id, request_date, status)
VALUES (1, 1, 1, CURDATE(), 'APPROVED');
SET SQL_SAFE_UPDATES = 0;
SELECT *
FROM marks
WHERE student_id = 1
AND subject_id = 1
AND exam_id = 1;
UPDATE marks
SET internal_marks = 25
WHERE student_id = 1
AND subject_id = 1
AND exam_id = 1;
-- =======================================================
-- after insert on marks flags a backlog subject when failed
-- ========================================================
DROP TRIGGER IF EXISTS trg_after_insert_marks_backlog;

delimiter //
create trigger trg_after_insert_marks_backlog
after insert on marks
for each row
begin
if new.result_status = 'Fail' then
insert into backlogs
(
student_id,
subject_id,
exam_id,
backlog_status
)
values
(
new.student_id,
new.subject_id,
new.exam_id,
'pending'
)
on duplicate key update
backlog_status = 'pending',
cleared_exam_id = null;
end if;
end //
delimiter ;
-- output --
INSERT INTO marks
(student_id, subject_id, exam_id, internal_marks, external_marks, result_status)
VALUES (2, 3, 1, 10, 20, 'FAIL');
SELECT *
FROM backlogs
WHERE student_id = 2 AND subject_id = 3 AND exam_id = 1;
-- =============================================
-- before delete on students is blocked once results are published
-- ===============================================
DELIMITER //
CREATE TRIGGER trg_before_delete_students
BEFORE DELETE ON students
FOR EACH ROW
BEGIN
    DECLARE student_published INT DEFAULT 0;
    SELECT COUNT(*)
    INTO student_published
    FROM exams e
    LEFT JOIN result_publications rp
        ON rp.exam_id = e.exam_id
       AND rp.dept_id = OLD.dept_id
    WHERE e.course_id = OLD.course_id
      AND (e.result_published = TRUE OR rp.publication_status = 'PUBLISHED');
    IF student_published > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Student cannot be deleted because examination results are published';
    END IF;
END //
DELIMITER ;
-- output to test trigger working or not---
SELECT student_id, roll_no, dept_id, course_id
FROM students
WHERE course_id IN (
    SELECT course_id
    FROM exams
    WHERE result_published = TRUE
);
DELETE FROM students
WHERE student_id = YOUR_STUDENT_ID;
DELETE FROM students
WHERE student_id = 11;
-- ==============================================
-- views
-- ===============================================
select * from semesters;     
select * from students;
select * from attendance;

-- v_attendance_storage
create view vw_attendance_storage as
select s.student_id,s.roll_no,s.first_name,s.last_name,sem.semester_number,sem.academic_year,a.total_classes,a.attended_classes,a.attendance_percentage
from students s join attendance a
on s.student_id=a.student_id
join semesters sem 
on a.semester_id=sem.semester_id
where attendance_percentage < 75;

-- ========================================
-- 2nd view
select * from subjects;
select * from exams;
select* from marks;

-- creating view of subject wise pass percentage
create view vw_subject_pass_percentage as
select s.subject_name,s.subject_id,e.exam_id,e.semester_id,e.exam_name,m.subject_id,m.exam_id,m.mark_id,m.total_marks
from subjects s
join marks m
on s.subject_id=m.subject_id
join exams e
on  m.exam_id=e.exam_id 
select * from vw_subject_pass_percentage;

-- ========================================
select * from departments;    
select * from students;
select * from subjects;
select * from courses;
select * from marks;
select * from exams;
-- create view of department wise topper
CREATE VIEW vw_department_toppers AS
WITH StudentTotals AS (
    SELECT 
        d.dept_id,
        d.dept_name,
        c.course_id,
        c.course_name,
        e.exam_id,
        e.exam_name,
        s.student_id,
        s.first_name,
        s.last_name,
        SUM(m.total_marks) AS grand_total,
        DENSE_RANK() OVER (
            PARTITION BY d.dept_id, e.exam_id 
            ORDER BY SUM(m.total_marks) DESC
        ) AS rnk
    FROM departments d
    JOIN students s ON d.dept_id = s.dept_id
    JOIN courses c ON s.course_id = c.course_id
    JOIN subjects sub ON sub.course_id = c.course_id
    JOIN marks m ON s.student_id = m.student_id AND sub.subject_id = m.subject_id
    JOIN exams e ON m.exam_id = e.exam_id AND e.course_id = c.course_id
    GROUP BY 
        d.dept_id, d.dept_name, 
        c.course_id, c.course_name, 
        e.exam_id, e.exam_name, 
        s.student_id, s.first_name, s.last_name
)
SELECT 
    dept_id,
    dept_name,
    course_id,
    course_name,
    exam_id,
    exam_name,
    student_id,
    first_name,
    last_name,
    grand_total
FROM StudentTotals
WHERE rnk = 1;
select * from vw_department_toppers;
-- ========================================
-- create view of failed students
-- =========================================
select * from students;
select * from subjects;
select * from marks;
select * from exams;
create view vw_failed_students as 
select m.mark_id, s.student_id,s.roll_no,
concat(s.first_name,' ',s.last_name)as student_name,
sub.subject_id,sub.subject_code,sub.subject_name,m.internal_marks,m.external_marks,m.total_marks
from marks m
join students s on m.student_id=s.student_id
join subjects sub on m.subject_id=sub.subject_id
where m.total_marks<35;
select * from vw_failed_students;
-- =======================================
-- creating view of students transcript
-- ========================================
select*from semesters;
select*from exams;
select*from courses;
create view vw_students_transcript as 
select s.student_id,s.roll_no,concat(s.first_name,' ',s.last_name)as student_name,
c.course_name,sub.subject_code,sub.subject_name,sub.credits,sem.semester_number,sem.academic_year,e.exam_name,e.exam_type,m.internal_marks,m.external_marks,m.total_marks from marks m
join students s on m.student_id=s.student_id join courses c on s.course_id=c.course_id join subjects sub on m.subject_id=sub.subject_id join exams e on m.exam_id=e.exam_id join semesters sem on e.semester_id=sem.semester_id;
select*from vw_students_transcript;
-- =========================================
-- creating view of subject wise toppers
-- ========================================
CREATE VIEW v_subject_toppers AS
SELECT
    m.subject_id,
    sub.subject_code,
    sub.subject_name,
    s.student_id,
    s.roll_no,
    CONCAT(s.first_name, ' ', s.last_name) AS student_name,
    m.exam_id,
    e.exam_name,
    m.total_marks,
    m.letter_grade,
    m.result_status
FROM marks m
JOIN students s
    ON m.student_id = s.student_id
JOIN subjects sub
    ON m.subject_id = sub.subject_id
JOIN exams e
    ON m.exam_id = e.exam_id
WHERE m.total_marks = (
    SELECT MAX(m2.total_marks)
    FROM marks m2
    WHERE m2.subject_id = m.subject_id
);
select*from v_subject_toppers;
-- ==================================
-- creating view of blacklog subjects
-- ==================================
CREATE VIEW v_backlog_students AS
SELECT
    b.backlog_id,
    s.student_id,
    s.roll_no,
    CONCAT(s.first_name, ' ', s.last_name) AS student_name,
    sub.subject_id,
    sub.subject_code,
    sub.subject_name,
    e.exam_id,
    e.exam_name,
    b.backlog_status,
    b.created_at,
    b.cleared_exam_id
FROM backlogs b
JOIN students s
    ON b.student_id = s.student_id
JOIN subjects sub
    ON b.subject_id = sub.subject_id
JOIN exams e
    ON b.exam_id = e.exam_id
WHERE b.backlog_status = 'PENDING';
select*from v_backlog_students;
-- =====================================
-- creating view of revalution status
-- =====================================
CREATE  VIEW v_revaluation_status AS
SELECT
    r.revaluation_id,
    s.student_id,
    s.roll_no,
    CONCAT(s.first_name, ' ', s.last_name) AS student_name,
    sub.subject_id,
    sub.subject_code,
    sub.subject_name,
    e.exam_id,
    e.exam_name,
    r.request_date,
    r.status,
    r.old_total,
    r.revised_total,
    r.outcome_notes
FROM revaluations r
JOIN students s
    ON r.student_id = s.student_id
JOIN subjects sub
    ON r.subject_id = sub.subject_id
JOIN exams e
    ON r.exam_id = e.exam_id;
select * from v_revaluation_status;
-- =======================================
-- this is about the views 
-- =======================================
-- =============================
-- now start with indexs
-- =============================
SHOW INDEX FROM students;

SHOW INDEX FROM marks;

SHOW INDEX FROM attendance;

SHOW INDEX FROM revaluations;

SHOW INDEX FROM students;
SHOW INDEX FROM marks;
SELECT
    TABLE_NAME,
    INDEX_NAME,
    NON_UNIQUE,
    GROUP_CONCAT(
        COLUMN_NAME
        ORDER BY SEQ_IN_INDEX
    ) AS indexed_columns
FROM information_schema.statistics
WHERE TABLE_SCHEMA = DATABASE()
AND TABLE_NAME IN (
    'students',
    'marks',
    'attendance',
    'revaluations'
)
GROUP BY TABLE_NAME, INDEX_NAME, NON_UNIQUE
ORDER BY TABLE_NAME, INDEX_NAME;
-- this are the indexs that are already exit in the tables
-- ==================================================
-- creating stored procedures
-- ==================================================
-- =====================================================
-- 1. SP_ENTER_MARKS
-- Enters student marks and automatically assigns grade.
-- =====================================================
DROP PROCEDURE IF EXISTS sp_enter_marks;

DELIMITER //

CREATE PROCEDURE sp_enter_marks(
    IN p_student_id INT,
    IN p_subject_id INT,
    IN p_exam_id INT,
    IN p_internal_marks DECIMAL(5,2),
    IN p_external_marks DECIMAL(5,2)
)
BEGIN
    DECLARE v_total DECIMAL(6,2);
    DECLARE v_grade VARCHAR(5);
    DECLARE v_grade_point DECIMAL(3,1);
    DECLARE v_status VARCHAR(10);
    DECLARE v_entry_status VARCHAR(20);

    IF p_internal_marks IS NULL
       OR p_internal_marks < 0
       OR p_internal_marks > 30
       OR p_external_marks IS NULL
       OR p_external_marks < 0
       OR p_external_marks > 70 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid marks. Internal: 0-30, External: 0-70';
    END IF;

    SELECT entry_status
    INTO v_entry_status
    FROM exam_entries
    WHERE student_id = p_student_id
      AND exam_id = p_exam_id;

    IF v_entry_status <> 'APPROVED'
       AND v_entry_status <> 'CONDONED' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Student is not approved for this exam';
    END IF;

    SET v_total = p_internal_marks + p_external_marks;

    SELECT grade_name, grade_point, result_status
    INTO v_grade, v_grade_point, v_status
    FROM grade_scale
    WHERE v_total BETWEEN minimum_marks AND maximum_marks
    LIMIT 1;

    INSERT INTO marks
    (
        student_id,
        subject_id,
        exam_id,
        internal_marks,
        external_marks,
        letter_grade,
        grade_point,
        result_status
    )
    VALUES
    (
        p_student_id,
        p_subject_id,
        p_exam_id,
        p_internal_marks,
        p_external_marks,
        v_grade,
        v_grade_point,
        v_status
    );

    SELECT *
    FROM marks
    WHERE student_id = p_student_id
      AND subject_id = p_subject_id
      AND exam_id = p_exam_id;
END //

DELIMITER ;
-- =====================================================
-- 2. SP_GENERATE_SEMESTER_RESULT
-- Calculates grades and result status for a semester.
-- =====================================================
DROP PROCEDURE IF EXISTS sp_generate_semester_result;

DELIMITER //

CREATE PROCEDURE sp_generate_semester_result(
    IN p_semester_id INT
)
BEGIN
    UPDATE marks m
    JOIN exams e
        ON m.exam_id = e.exam_id
    JOIN grade_scale g
        ON m.total_marks BETWEEN
           g.minimum_marks AND g.maximum_marks
    SET
        m.letter_grade = g.grade_name,
        m.grade_point = g.grade_point,
        m.result_status = g.result_status
    WHERE e.semester_id = p_semester_id;

    SELECT
        m.student_id,
        s.roll_no,
        CONCAT(s.first_name, ' ', s.last_name) AS student_name,
        m.subject_id,
        sub.subject_name,
        e.exam_name,
        m.internal_marks,
        m.external_marks,
        m.total_marks,
        m.letter_grade,
        m.grade_point,
        m.result_status
    FROM marks m
    JOIN students s
        ON m.student_id = s.student_id
    JOIN subjects sub
        ON m.subject_id = sub.subject_id
    JOIN exams e
        ON m.exam_id = e.exam_id
    WHERE e.semester_id = p_semester_id
    ORDER BY s.student_id, sub.subject_id;
END //
DELIMITER ;
-- =====================================================
-- 3. SP_PUBLISH_RANK_LIST
-- Publishes department results for a semester
-- and displays the student rank list.
-- =====================================================
DROP PROCEDURE IF EXISTS sp_publish_rank_list;
DELIMITER //
CREATE PROCEDURE sp_publish_rank_list(
    IN p_dept_id INT,
    IN p_semester_id INT
)
BEGIN
    DECLARE v_count INT DEFAULT 0;
    SELECT COUNT(*)
    INTO v_count
    FROM marks m
    JOIN students s
        ON m.student_id = s.student_id
    JOIN exams e
        ON m.exam_id = e.exam_id
    WHERE s.dept_id = p_dept_id
      AND e.semester_id = p_semester_id;
    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No results found for this department and semester';
    END IF;

    INSERT INTO result_publications
    (
        exam_id,
        dept_id,
        published_at,
        publication_status
    )
    SELECT DISTINCT
        e.exam_id,
        p_dept_id,
        NOW(),
        'PUBLISHED'
    FROM exams e
    JOIN courses c
        ON e.course_id = c.course_id
    WHERE c.dept_id = p_dept_id
      AND e.semester_id = p_semester_id
      AND EXISTS (
          SELECT 1
          FROM marks m
          JOIN students s
              ON m.student_id = s.student_id
          WHERE m.exam_id = e.exam_id
            AND s.dept_id = p_dept_id
      )
    ON DUPLICATE KEY UPDATE
        published_at = NOW(),
        publication_status = 'PUBLISHED';
    UPDATE exams e
    JOIN courses c
        ON e.course_id = c.course_id
    SET e.result_published = TRUE
    WHERE c.dept_id = p_dept_id
      AND e.semester_id = p_semester_id;
    SELECT
        DENSE_RANK() OVER (
            ORDER BY SUM(m.total_marks) DESC
        ) AS student_rank,
        s.student_id,
        s.roll_no,
        CONCAT(s.first_name, ' ', s.last_name) AS student_name,
        SUM(m.total_marks) AS total_marks,
        COUNT(m.mark_id) AS subjects_count,
        SUM(m.result_status = 'PASS') AS passed_subjects,
        SUM(m.result_status = 'FAIL') AS failed_subjects
    FROM marks m
    JOIN students s
        ON m.student_id = s.student_id
    JOIN exams e
        ON m.exam_id = e.exam_id
    WHERE s.dept_id = p_dept_id
      AND e.semester_id = p_semester_id
    GROUP BY
        s.student_id,
        s.roll_no,
        s.first_name,
        s.last_name
    ORDER BY total_marks DESC;
END //
DELIMITER ;
-- =====================================================
-- 4. SP_STUDENT_TRANSCRIPT
-- Displays the complete academic transcript of a student.
-- =====================================================
DROP PROCEDURE IF EXISTS sp_student_transcript;

DELIMITER //

CREATE PROCEDURE sp_student_transcript(
    IN p_student_id INT
)
BEGIN
    SELECT
        s.student_id,
        s.roll_no,
        CONCAT(s.first_name, ' ', s.last_name) AS student_name,
        sub.subject_code,
        sub.subject_name,
        sem.semester_number,
        sem.academic_year,
        e.exam_name,
        m.internal_marks,
        m.external_marks,
        m.total_marks,
        m.letter_grade,
        m.grade_point,
        m.result_status
    FROM marks m
    JOIN students s
        ON m.student_id = s.student_id
    JOIN subjects sub
        ON m.subject_id = sub.subject_id
    JOIN exams e
        ON m.exam_id = e.exam_id
    JOIN semesters sem
        ON e.semester_id = sem.semester_id
    WHERE s.student_id = p_student_id
    ORDER BY
        sem.academic_year,
        sem.semester_number,
        e.exam_date;
END //

DELIMITER ;
-- =====================================================
-- 5. SP_CALCULATE_ATTENDANCE
-- Calculates attendance using exact semester_id.
-- Avoids mixing repeated semester numbers.
-- =====================================================
DROP PROCEDURE IF EXISTS sp_calculate_attendance;
DELIMITER //
CREATE PROCEDURE sp_calculate_attendance(
    IN p_student_id INT,
    IN p_semester_id INT
)
BEGIN
    SELECT
        s.student_id,
        CONCAT(s.first_name, ' ', s.last_name) AS student_name,
        sem.semester_number,
        sem.academic_year,
        SUM(a.attended_classes) AS attended_classes,
        SUM(a.total_classes) AS total_classes,
        CASE
            WHEN SUM(a.total_classes) = 0 THEN 0
            ELSE ROUND(
                SUM(a.attended_classes) /
                SUM(a.total_classes) * 100, 2
            )
        END AS attendance_percentage
    FROM attendance a
    JOIN students s
        ON a.student_id = s.student_id
    JOIN semesters sem
        ON a.semester_id = sem.semester_id
    WHERE a.student_id = p_student_id
      AND a.semester_id = p_semester_id
    GROUP BY
        s.student_id,
        s.first_name,
        s.last_name,
        sem.semester_id,
        sem.semester_number,
        sem.academic_year;
END //

DELIMITER ;

-- =====================================================
-- 6. SP_REQUEST_REVALUATION
-- Checks marks before SELECT INTO.
-- Prevents duplicate pending requests.
-- =====================================================
DROP PROCEDURE IF EXISTS sp_request_revaluation;

DELIMITER //

CREATE PROCEDURE sp_request_revaluation(
    IN p_student_id INT,
    IN p_subject_id INT
)
BEGIN
    DECLARE v_exam_id INT;
    DECLARE v_total DECIMAL(5,2);
    DECLARE v_count INT DEFAULT 0;
    DECLARE v_pending INT DEFAULT 0;

    SELECT COUNT(*)
    INTO v_count
    FROM marks
    WHERE student_id = p_student_id
      AND subject_id = p_subject_id;

    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'No marks found for this student and subject';
    END IF;
    SELECT
        m.exam_id,
        m.total_marks
    INTO
        v_exam_id,
        v_total
    FROM marks m
    JOIN exams e
        ON m.exam_id = e.exam_id
    WHERE m.student_id = p_student_id
      AND m.subject_id = p_subject_id
    ORDER BY
        e.exam_date DESC,
        m.exam_id DESC
    LIMIT 1;
    SELECT COUNT(*)
    INTO v_pending
    FROM revaluations
    WHERE student_id = p_student_id
      AND subject_id = p_subject_id
      AND exam_id = v_exam_id
      AND status = 'PENDING';
    IF v_pending > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Revaluation request is already pending';
    END IF;
    INSERT INTO revaluations
    (
	student_id,
        subject_id,
        exam_id,
        request_date,
        status,
        old_total,
        revised_total,
        outcome_notes
    )
    VALUES
    (
        p_student_id,
        p_subject_id,
        v_exam_id,
        CURDATE(),
        'PENDING',
        v_total,
        NULL,
        'Revaluation request submitted'
    );

    SELECT *
    FROM revaluations
    WHERE student_id = p_student_id
      AND subject_id = p_subject_id
      AND exam_id = v_exam_id;
END //
DELIMITER ;
-- =====================================================
-- 7. SP_APPLY_GRACE_MARKS
-- Gives grace marks to failed students.
-- Updates grade details and lets the existing
-- AFTER UPDATE marks trigger handle audit logging.
-- =====================================================
DROP PROCEDURE IF EXISTS sp_apply_grace_marks;
DELIMITER //
CREATE PROCEDURE sp_apply_grace_marks(
    IN p_subject_id INT,
    IN p_max_grace DECIMAL(5,2)
)
BEGIN
    IF p_max_grace IS NULL OR p_max_grace <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Grace marks must be greater than zero';
    END IF;
    UPDATE marks m
    JOIN grade_scale g
        ON (
            m.total_marks +
            LEAST(p_max_grace, 40.00 - m.total_marks)
        ) BETWEEN g.minimum_marks AND g.maximum_marks
    SET
        m.external_marks =
            m.external_marks +
            LEAST(p_max_grace, 40.00 - m.total_marks),
        m.letter_grade = g.grade_name,
        m.grade_point = g.grade_point,
        m.result_status = g.result_status
    WHERE m.subject_id = p_subject_id
      AND m.total_marks < 40.00;
    SELECT
        mark_id,
        student_id,
        subject_id,
        internal_marks,
        external_marks,
        total_marks,
        letter_grade,
        grade_point,
        result_status
    FROM marks
    WHERE subject_id = p_subject_id;
END //
DELIMITER ;
-- =====================================================
-- 8. SP_CLASS_RESULT_SUMMARY
-- Displays department-wise result summary for a semester.
-- =====================================================

DROP PROCEDURE IF EXISTS sp_class_result_summary;
DELIMITER //
CREATE PROCEDURE sp_class_result_summary(
    IN p_dept_id INT,
    IN p_semester_id INT
)
BEGIN
    SELECT
        d.dept_id,
        d.dept_name,
        sem.semester_number,
        sem.academic_year,
        COUNT(DISTINCT m.student_id) AS total_students,
        COUNT(m.mark_id) AS total_subject_results,
        SUM(m.result_status = 'PASS') AS passed_results,
        SUM(m.result_status = 'FAIL') AS failed_results,
        ROUND(AVG(m.total_marks), 2) AS average_marks,
        ROUND(
            SUM(m.result_status = 'PASS') * 100.0 /
            NULLIF(COUNT(m.mark_id), 0),
            2
        ) AS pass_percentage
    FROM departments d
    JOIN students s
        ON d.dept_id = s.dept_id
    JOIN marks m
        ON s.student_id = m.student_id
    JOIN exams e
        ON m.exam_id = e.exam_id
    JOIN semesters sem
        ON e.semester_id = sem.semester_id
    WHERE d.dept_id = p_dept_id
      AND e.semester_id = p_semester_id
    GROUP BY
        d.dept_id,
        d.dept_name,
        sem.semester_id,
        sem.semester_number,
        sem.academic_year;
END //

DELIMITER ;
SHOW PROCEDURE STATUS
WHERE Db = 'student_result_management';
-- 9th stored procedure according to the question no 9
DROP PROCEDURE IF EXISTS sp_approve_condonation;
DELIMITER //
CREATE PROCEDURE sp_approve_condonation(
    IN p_student_id INT,
    IN p_exam_id INT,
    IN p_reason VARCHAR(255)
)
BEGIN
    DECLARE v_attendance DECIMAL(5,2);
    DECLARE v_entry_count INT DEFAULT 0;
    DECLARE v_exam_count INT DEFAULT 0;
    -- Check whether exam exists
    SELECT COUNT(*)
    INTO v_exam_count
    FROM exams
    WHERE exam_id = p_exam_id;
    IF v_exam_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid exam ID';
    END IF;
    -- Check reason
    IF p_reason IS NULL OR TRIM(p_reason) = '' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Condonation reason is required';
    END IF;
    -- Calculate student's average attendance
    SELECT AVG(attendance_percentage)
    INTO v_attendance
    FROM attendance
    WHERE student_id = p_student_id;
    IF v_attendance IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Attendance record not found';
    ELSEIF v_attendance >= 75 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Student does not require condonation';
    END IF;
    -- Check existing exam entry
    SELECT COUNT(*)
    INTO v_entry_count
    FROM exam_entries
    WHERE student_id = p_student_id
      AND exam_id = p_exam_id;
    IF v_entry_count = 0 THEN
        INSERT INTO exam_entries
        (
            student_id,
            exam_id,
            entry_status,
            approval_reason
        )
        VALUES
        (
            p_student_id,
            p_exam_id,
            'CONDONED',
            p_reason
        );
    ELSE
        UPDATE exam_entries
        SET entry_status = 'CONDONED',
            approval_reason = p_reason
        WHERE student_id = p_student_id
          AND exam_id = p_exam_id
          AND entry_status = 'BLOCKED';
        IF ROW_COUNT() = 0 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT =
            'No blocked exam entry found for this student';
        END IF;
    END IF;
    -- Display final result
    SELECT *
    FROM exam_entries
    WHERE student_id = p_student_id
      AND exam_id = p_exam_id;
END //
DELIMITER ;
-- ==================================
-- out put stored procedures 
-- ==================================
SET SQL_SAFE_UPDATES = 0;
CALL sp_enter_marks(1, 1, 11, 25, 60);
SELECT *
FROM marks
WHERE student_id = 1
AND subject_id = 1
AND exam_id = 11;

CALL sp_generate_semester_result(1);
SHOW CREATE PROCEDURE sp_generate_semester_result;
SELECT *
FROM semesters
WHERE semester_id = 1;
SHOW TRIGGERS
WHERE `Table` = 'marks';

-- 3 procedure
CALL sp_publish_rank_list(1, 1);

-- 4 procedure
CALL sp_student_transcript(1);

-- 5 procedure
CALL sp_calculate_attendance(1, 1);

-- 6 procedure
CALL sp_request_revaluation(1, 1);

-- 7 procedure
CALL sp_apply_grace_marks(8, 5);
SHOW TABLES LIKE '%reval%';

SHOW CREATE PROCEDURE sp_apply_grace_marks;

SELECT ROUTINE_DEFINITION
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = 'student_result_management'
  AND ROUTINE_NAME = 'sp_apply_grace_marks'
  AND ROUTINE_TYPE = 'PROCEDURE';
  
  CALL sp_apply_grace_marks(8, 5);
SELECT
    ROUTINE_NAME,
    ROUTINE_DEFINITION
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = 'student_result_management'
  AND ROUTINE_NAME = 'sp_apply_grace_marks';
  
SHOW CREATE TRIGGER trg_after_update_marks_revalution;
SHOW CREATE TRIGGER trg_after_update_marks_audit;

CALL sp_apply_grace_marks(8, 5);

SELECT
    mark_id,
    student_id,
    subject_id,
    internal_marks,
    external_marks,
    total_marks,
    letter_grade,
    grade_point,
    result_status
FROM marks
WHERE subject_id = 8;

SELECT *
FROM revaluations;

-- 8 procedure
CALL sp_class_result_summary(1, 1);

-- =======================================
-- CTE functions for windows
-- =======================================
-- CTE for semester GPA then RANK() OVER (PARTITION BY dept ORDER BY gpa DESC)
WITH semester_gpa AS
(
SELECT
        s.student_id,
        s.roll_no,
        s.first_name,
        s.last_name,
        s.dept_id,
        sem.semester_id,
        sem.semester_number,
        sem.academic_year,
        ROUND(
            SUM(m.grade_point * sub.credits) /
            NULLIF(SUM(sub.credits), 0),
            2
        ) AS GPA
    FROM students s
    JOIN marks m
        ON s.student_id = m.student_id
    JOIN subjects sub
        ON m.subject_id = sub.subject_id
    JOIN exams e
        ON m.exam_id = e.exam_id
    JOIN semesters sem
        ON e.semester_id = sem.semester_id
    WHERE e.exam_type = 'REGULAR'
      AND m.grade_point IS NOT NULL
    GROUP BY
        s.student_id,
        s.roll_no,
        s.first_name,
        s.last_name,
        s.dept_id,
        sem.semester_id,
        sem.semester_number,
        sem.academic_year
)
SELECT
    student_id,
    roll_no,
    CONCAT(first_name, ' ', last_name) AS student_name,
    dept_id,
    semester_number,
    academic_year,
    GPA,
    RANK() OVER
    (
	PARTITION BY dept_id, semester_id
        ORDER BY GPA DESC
    ) AS student_rank,
    NTILE(4) OVER
    (
	PARTITION BY dept_id, semester_id
        ORDER BY GPA DESC, student_id
    ) AS performance_quartile
FROM semester_gpa
ORDER BY
    dept_id,
    semester_id,
    GPA DESC;
    
-- =====================================
-- queries
-- =====================================
-- Q1. [Reporting] Calculate semester GPA per student and rank students within their department. (CTE, RANK PARTITION BY)
WITH semester_gpa AS
(
SELECT
        s.student_id,
        s.roll_no,
        s.first_name,
        s.last_name,
        s.dept_id,
        sem.semester_id,
        sem.semester_number,
        sem.academic_year,
        ROUND(
            SUM(m.grade_point * sub.credits) /
            NULLIF(SUM(sub.credits), 0),
            2
        ) AS GPA
    FROM students s
    JOIN marks m
        ON s.student_id = m.student_id
    JOIN subjects sub
        ON m.subject_id = sub.subject_id
    JOIN exams e
        ON m.exam_id = e.exam_id
    JOIN semesters sem
        ON e.semester_id = sem.semester_id
    WHERE e.exam_type = 'REGULAR'
      AND m.grade_point IS NOT NULL
    GROUP BY
        s.student_id,
        s.roll_no,
        s.first_name,
        s.last_name,
        s.dept_id,
        sem.semester_id,
        sem.semester_number,
        sem.academic_year
)
SELECT
    student_id,
    roll_no,
    CONCAT(first_name, ' ', last_name) AS student_name,
    dept_id,
    semester_number,
    academic_year,
    GPA,
    RANK() OVER
    (
	PARTITION BY dept_id, semester_id
        ORDER BY GPA DESC
    ) AS student_rank,
    NTILE(4) OVER
    (
	PARTITION BY dept_id, semester_id
        ORDER BY GPA DESC, student_id
    ) AS performance_quartile
FROM semester_gpa
ORDER BY
    dept_id,
    semester_id,
    GPA DESC;
-- ==========================================================
-- 2 Q2. [Reporting] Show subject-wise pass percentage and average marks, flagging subjects with pass percentage below 60. (aggregation, CASE)
-- ===============================================================
SELECT
    sub.subject_id,
    sub.subject_code,
    sub.subject_name,
COUNT(m.mark_id) AS total_students,
SUM(
CASE
WHEN m.result_status = 'PASS' THEN 1
ELSE 0
	END
) AS passed_students,
ROUND(
SUM(
CASE
WHEN m.result_status = 'PASS' THEN 1
ELSE 0
END
) * 100.0 / NULLIF(COUNT(m.mark_id), 0),
2
) AS pass_percentage,
ROUND(AVG(m.total_marks), 2) AS average_marks,
CASE
WHEN COUNT(m.mark_id) = 0 THEN 'NO DATA'
WHEN
SUM(CASE WHEN m.result_status = 'PASS' THEN 1 ELSE 0 END)
* 100.0 / COUNT(m.mark_id) < 60
THEN 'BELOW 60%'
ELSE '60% OR ABOVE'
END AS performance_status
FROM subjects sub
LEFT JOIN marks m
    ON sub.subject_id = m.subject_id
GROUP BY
    sub.subject_id,
    sub.subject_code,
    sub.subject_name
ORDER BY sub.subject_id;
-- ======================================================================
-- Q3. [Reporting] Find students whose GPA improved in three consecutive semesters. (LAG)
-- ======================================================================
WITH semester_gpa AS
(
    SELECT
        s.student_id,
        s.roll_no,
        CONCAT(s.first_name, ' ', s.last_name) AS student_name,
        s.dept_id,
        sem.semester_id,
        sem.semester_number,
        sem.academic_year,
        ROUND(
            SUM(m.grade_point * sub.credits) /
            NULLIF(SUM(sub.credits), 0),
            2
        ) AS GPA
    FROM students s
    JOIN marks m
        ON s.student_id = m.student_id

    JOIN subjects sub
        ON m.subject_id = sub.subject_id
    JOIN exams e
        ON m.exam_id = e.exam_id

    JOIN semesters sem
        ON e.semester_id = sem.semester_id
    WHERE e.exam_type = 'REGULAR'
      AND m.grade_point IS NOT NULL
GROUP BY
        s.student_id,
        s.roll_no,
        s.first_name,
        s.last_name,
        s.dept_id,
        sem.semester_id,
        sem.semester_number,
        sem.academic_year
),
gpa_history AS
(
SELECT
        *,
        LAG(GPA, 1) OVER
        (
            PARTITION BY student_id
            ORDER BY academic_year, semester_number
        ) AS previous_gpa,
        LAG(GPA, 2) OVER
        (
            PARTITION BY student_id
            ORDER BY academic_year, semester_number
        ) AS two_semesters_ago_gpa,
        LAG(semester_number, 1) OVER
        (
            PARTITION BY student_id
            ORDER BY academic_year, semester_number
        ) AS previous_semester,
        LAG(semester_number, 2) OVER
        (
            PARTITION BY student_id
            ORDER BY academic_year, semester_number
        ) AS two_semesters_ago
    FROM semester_gpa
)
SELECT
    student_id,
    roll_no,
    student_name,
    dept_id,
    academic_year,
    two_semesters_ago AS first_semester,
    previous_semester AS second_semester,
    semester_number AS third_semester,
    two_semesters_ago_gpa,
    previous_gpa,
    GPA AS current_gpa
FROM gpa_history
WHERE
    semester_number = previous_semester + 1
    AND previous_semester = two_semesters_ago + 1
    AND GPA > previous_gpa
    AND previous_gpa > two_semesters_ago_gpa
ORDER BY student_id;
-- =====================================================
-- 4Q  [Reporting] List students with attendance below 75 percent in any subject but marks above the class average. (joins, subquery)
-- ======================================================
SELECT
    s.student_id,
    s.roll_no,
    CONCAT(s.first_name, ' ', s.last_name) AS student_name,
    sub.subject_code,
    sub.subject_name,
    a.attendance_percentage,
    m.total_marks,
    class_avg.average_marks
FROM students s
JOIN attendance a
    ON s.student_id = a.student_id
JOIN subjects sub
    ON a.subject_id = sub.subject_id

JOIN marks m
    ON m.student_id = s.student_id
    AND m.subject_id = a.subject_id
JOIN exams e
    ON m.exam_id = e.exam_id
    AND e.semester_id = a.semester_id
JOIN
(
    SELECT
        m2.subject_id,
        e2.semester_id,
        AVG(m2.total_marks) AS average_marks
    FROM marks m2
    JOIN exams e2
        ON m2.exam_id = e2.exam_id
    WHERE e2.exam_type = 'REGULAR'
    GROUP BY
        m2.subject_id,
        e2.semester_id
) AS class_avg
    ON class_avg.subject_id = m.subject_id
    AND class_avg.semester_id = e.semester_id
WHERE a.attendance_percentage < 75
  AND e.exam_type = 'REGULAR'
  AND m.total_marks > class_avg.average_marks
ORDER BY s.student_id;
-- ====================================================
-- 5Q [Reporting] Show the number of backlogs per student and departments where more than 20 percent of students have backlogs. (GROUP BY, HAVING)
-- =====================================================

SELECT
    s.student_id,
    s.roll_no,
    CONCAT(s.first_name, ' ', s.last_name) AS student_name,
    d.dept_name,

    COUNT(
	CASE
	WHEN b.backlog_status = 'PENDING' THEN b.backlog_id
	END
    ) AS pending_backlogs
FROM students s
JOIN departments d
    ON s.dept_id = d.dept_id
LEFT JOIN backlogs b
    ON s.student_id = b.student_id
GROUP BY
    s.student_id,
    s.roll_no,
    s.first_name,
    s.last_name,
    d.dept_name
ORDER BY pending_backlogs DESC, s.student_id;
-- Departments where more than 20% of students have pending backlogs
SELECT
    d.dept_id,
    d.dept_name,
    COUNT(DISTINCT s.student_id) AS total_students,
    COUNT(DISTINCT
        CASE
            WHEN b.backlog_status = 'PENDING'
            THEN s.student_id
        END
    ) AS students_with_backlogs,
    ROUND(
        COUNT(DISTINCT
            CASE
                WHEN b.backlog_status = 'PENDING'
                THEN s.student_id
            END
        ) * 100.0 /
	NULLIF(COUNT(DISTINCT s.student_id), 0),
       2
    ) AS backlog_percentage
FROM departments d
JOIN students s
    ON d.dept_id = s.dept_id
LEFT JOIN backlogs b
    ON s.student_id = b.student_id
GROUP BY
    d.dept_id,
    d.dept_name
HAVING backlog_percentage > 20
ORDER BY backlog_percentage DESC;
-- =====================================================================
-- 6Q  [Reporting] Divide students of each subject into marks quartiles. (NTILE(4))
-- =====================================================================
SELECT
    s.student_id,
    s.roll_no,
    CONCAT(s.first_name, ' ', s.last_name) AS student_name,
    sub.subject_code,
    sub.subject_name,
    e.exam_name,
    m.total_marks,
NTILE(4) OVER
(
PARTITION BY m.subject_id, m.exam_id
ORDER BY m.total_marks DESC, s.student_id
) AS marks_quartile
FROM marks m
JOIN students s
ON m.student_id = s.student_id
JOIN subjects sub
ON m.subject_id = sub.subject_id
JOIN exams e
ON m.exam_id = e.exam_id
WHERE e.exam_type = 'REGULAR'
ORDER BY
    m.subject_id,
    m.exam_id,
    m.total_marks DESC;
-- =======================================================================
-- 7Q . [Reporting] Compare internal and external marks and list students whose external marks are 20 percent lower than internal. (joins, arithmetic)
-- ========================================================================
SELECT
    s.student_id,
    s.roll_no,
    CONCAT(s.first_name, ' ', s.last_name) AS student_name,
    sub.subject_code,
    sub.subject_name,
    m.internal_marks,
    m.external_marks,
    ROUND(
        (m.internal_marks / 30.0) * 100,
        2
    ) AS internal_percentage,
    ROUND(
        (m.external_marks / 70.0) * 100,
        2
    ) AS external_percentage,
    ROUND(
        (
            (m.internal_marks / 30.0) -
            (m.external_marks / 70.0)
        ) * 100,
        2
    ) AS percentage_difference
FROM marks m
JOIN students s
    ON m.student_id = s.student_id
JOIN subjects sub
    ON m.subject_id = sub.subject_id
JOIN exams e
    ON m.exam_id = e.exam_id
WHERE
    (m.external_marks / 70.0)
    <=
    (m.internal_marks / 30.0) * 0.80
ORDER BY s.student_id;
-- ===========================================================
-- 8QA faculty member enters 105 marks. Show the validation trigger rejecting the entry. (BEFORE INSERT trigger, SIGNAL)
-- ===========================================================
SHOW CREATE TRIGGER trg_before_insert_marks;
INSERT INTO marks
(student_id,subject_id,exam_id,internal_marks,external_marks)
VALUES
(1, 13, 11, 35, 70);
-- ========================================================

-- =========================================================
SHOW CREATE TRIGGER trg_before_insert_exam_entries;
SHOW PROCEDURE STATUS
WHERE Db = DATABASE()
AND Name LIKE '%condonation%';
SHOW TRIGGERS;
SELECT
    student_id,
    AVG(attendance_percentage) AS average_attendance
FROM attendance
WHERE student_id = 4
GROUP BY student_id;
INSERT INTO exam_entries
(student_id, exam_id, entry_status, approval_reason)
VALUES
(4, 4, 'APPROVED', 'Applying for examination');
DESCRIBE attendance;
SHOW CREATE PROCEDURE sp_approve_condonation;
CALL sp_approve_condonation(
    4,
    4,
    'Medical reason - condonation approved'
);
SELECT
    student_id,
    exam_id,
    entry_status,
    approval_reason
FROM exam_entries
WHERE student_id = 4
  AND exam_id = 4;
  
 -- ================================================
 -- 10Q  [Scenario] Revaluation changes a grade from F to D. Show the audit entry, recalculated GPA and removed backlog flag. (AFTER UPDATE trigger, function)
-- ================================================================================
-- 1. Display failed students
SELECT *
FROM marks
WHERE result_status = 'FAIL';
-- 2. Create revaluation request
INSERT INTO revaluations
(
    student_id,
    subject_id,
    exam_id,
    request_date,
    status,
    old_total
)
VALUES
(13, 1, 1, CURDATE(), 'APPROVED',35.00);
-- 3. Update marks
-- Existing triggers update revaluation and audit records
UPDATE marks
SET external_marks = 25.00
WHERE student_id = 13
  AND subject_id = 1
  AND exam_id = 1;
-- 4. Recalculate grade using grade_scale
UPDATE marks m
JOIN grade_scale g
    ON m.total_marks BETWEEN g.minimum_marks
                         AND g.maximum_marks
SET
    m.letter_grade = g.grade_name,
    m.grade_point = g.grade_point,
    m.result_status = g.result_status
WHERE m.student_id = 13
  AND m.subject_id = 1
  AND m.exam_id = 1;
-- 5. Clear backlog
UPDATE backlogs
SET
    backlog_status = 'CLEARED',
    cleared_exam_id = 1
WHERE student_id = 13
  AND subject_id = 1
  AND exam_id = 1
  AND backlog_status = 'PENDING';
-- 6. Verify revaluation
SELECT *
FROM revaluations
WHERE student_id = 13
  AND subject_id = 1
  AND exam_id = 1;
-- 7. Verify audit entry
SELECT *
FROM marks_audit
WHERE mark_id = 28;
-- 8. Verify updated marks
SELECT
    student_id,
    subject_id,
    exam_id,
    total_marks,
    letter_grade,
    grade_point,
    result_status
FROM marks
WHERE student_id = 13
  AND subject_id = 1
  AND exam_id = 1;
-- 9. Verify backlog
SELECT *
FROM backlogs
WHERE student_id = 13
  AND subject_id = 1
  AND exam_id = 1;
-- 10. Calculate GPA
SELECT fn_gpa(13, 1) AS student_gpa;
-- ============================================================
-- 11Q Results are published and a faculty tries to edit marks. Show the block and the formal correction procedure with approval. (trigger, procedure)
-- =====================================================================
  DELIMITER //
CREATE TRIGGER trg_before_update_published_marks
BEFORE UPDATE ON marks
FOR EACH ROW
BEGIN
    DECLARE v_published INT DEFAULT 0;
    DECLARE v_approved INT DEFAULT 0;
    IF NOT (OLD.internal_marks <=> NEW.internal_marks)
       OR NOT (OLD.external_marks <=> NEW.external_marks) THEN

        SELECT COUNT(*)
        INTO v_published
        FROM exams e
        JOIN students s
            ON s.student_id = NEW.student_id
        LEFT JOIN result_publications rp
            ON rp.exam_id = e.exam_id
           AND rp.dept_id = s.dept_id
        WHERE e.exam_id = NEW.exam_id
          AND (
              e.result_published = TRUE
              OR rp.publication_status = 'PUBLISHED'
          );
        SELECT COUNT(*)
        INTO v_approved
        FROM correction_requests
        WHERE mark_id = OLD.mark_id
          AND request_status = 'APPROVED';
        IF v_published > 0 AND v_approved = 0 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT =
		'Cannot edit published marks without approved correction';
        END IF;
    END IF;
END //
DELIMITER ;
SELECT mark_id, student_id, subject_id, exam_id,
       internal_marks, external_marks
FROM marks
WHERE student_id = 11
  AND subject_id = 1
  AND exam_id = 1;
  SELECT *
FROM correction_requests
WHERE mark_id = 26;
UPDATE marks
SET external_marks = external_marks + 1
WHERE mark_id = 26;
SELECT mark_id, internal_marks, external_marks, total_marks
FROM marks
WHERE mark_id = 26;
INSERT INTO correction_requests
(mark_id, requested_by, request_reason, request_status, requested_at)
VALUES
(26, 1, 'Request to correct external marks after result publication',
 'PENDING', NOW());
SELECT *
FROM correction_requests
WHERE mark_id = 26;
DELIMITER //

DROP PROCEDURE IF EXISTS sp_approve_mark_correction //
delimiter //
CREATE PROCEDURE sp_approve_mark_correction(
    IN p_correction_id INT,
    IN p_approved_by INT,
    IN p_new_internal_marks DECIMAL(5,2),
    IN p_new_external_marks DECIMAL(5,2)
)
BEGIN
    DECLARE v_mark_id INT;
    DECLARE v_total DECIMAL(6,2);
    DECLARE v_grade_name VARCHAR(10);
    DECLARE v_grade_point DECIMAL(4,2);
    DECLARE v_result_status VARCHAR(10);

    DECLARE v_count INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
END;
    START TRANSACTION;
    -- Check whether the approver exists
    SELECT COUNT(*) INTO v_count
    FROM faculty
    WHERE faculty_id = p_approved_by;

    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid approving faculty ID';
    END IF;
    -- Check whether the correction request is pending
    SELECT COUNT(*) INTO v_count
    FROM correction_requests
    WHERE correction_id = p_correction_id
      AND request_status = 'PENDING';
    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Pending correction request not found';
    END IF;
    SELECT mark_id INTO v_mark_id
    FROM correction_requests
    WHERE correction_id = p_correction_id
      AND request_status = 'PENDING'
    FOR UPDATE;

    -- Validate marks
    IF p_new_internal_marks < 0
       OR p_new_internal_marks > 30
       OR p_new_external_marks < 0
       OR p_new_external_marks > 70 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid marks range';
    END IF;
    SET v_total =
        p_new_internal_marks + p_new_external_marks;
    -- Find the matching grade
    SELECT COUNT(*) INTO v_count
    FROM grade_scale
    WHERE v_total BETWEEN minimum_marks AND maximum_marks;

    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Grade not found for total marks';
    END IF;
    SELECT grade_name, grade_point, result_status
    INTO v_grade_name, v_grade_point, v_result_status
    FROM grade_scale
    WHERE v_total BETWEEN minimum_marks AND maximum_marks
    LIMIT 1;
    -- Approve the correction request
    UPDATE correction_requests
    SET request_status = 'APPROVED',
        approved_by = p_approved_by,
        approved_at = NOW()
    WHERE correction_id = p_correction_id;
    -- Update the marks
    UPDATE marks
    SET internal_marks = p_new_internal_marks,
        external_marks = p_new_external_marks,
        letter_grade = v_grade_name,
        grade_point = v_grade_point,
        result_status = v_result_status
    WHERE mark_id = v_mark_id;
    COMMIT;
END //
DELIMITER ;
SHOW PROCEDURE STATUS
WHERE Db = DATABASE()
AND Name = 'sp_approve_mark_correction';
SHOW PROCEDURE STATUS
WHERE Db = DATABASE()
AND Name = 'sp_approve_mark_correction';
CALL sp_approve_mark_correction(1, 1, 24, 55);
SELECT mark_id, student_id, subject_id,
       internal_marks, external_marks,
       total_marks, letter_grade,
       grade_point, result_status
FROM marks
WHERE mark_id = 26;
SELECT *
FROM correction_requests
WHERE correction_id = 1;
SELECT 
    *
FROM
    marks_audit
WHERE
    mark_id = 26
ORDER BY changed_at DESC;
-- ==========================================================================
-- 12Q Run the result procedure for 500 students where one student has a missing subject mark, and show the batch continuing while logging the failure. (procedure, handler, log table)
-- ============================================================================
SHOW CREATE PROCEDURE sp_generate_semester_result;
SELECT COUNT(*) AS total_students
FROM students;
DESCRIBE result_error_log;
SELECT ROUTINE_DEFINITION
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = DATABASE()
  AND ROUTINE_NAME = 'sp_generate_semester_result'
  AND ROUTINE_TYPE = 'PROCEDURE';
  SELECT CHAR_LENGTH(ROUTINE_DEFINITION) AS procedure_length
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = DATABASE()
  AND ROUTINE_NAME = 'sp_generate_semester_result'
  AND ROUTINE_TYPE = 'PROCEDURE';
  SELECT SUBSTRING(ROUTINE_DEFINITION, 1, 500) AS procedure_part_1
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = DATABASE()
AND ROUTINE_NAME = 'sp_generate_semester_result';
SELECT SUBSTRING(ROUTINE_DEFINITION, 501, 500) AS procedure_part_2
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = DATABASE()
AND ROUTINE_NAME = 'sp_generate_semester_result';
SELECT
    1 AS part,
    SUBSTRING(ROUTINE_DEFINITION, 1, 200) AS sql_text
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = DATABASE()
AND ROUTINE_NAME = 'sp_generate_semester_result'
UNION ALL
SELECT 2, SUBSTRING(ROUTINE_DEFINITION, 201, 200)
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = DATABASE()
AND ROUTINE_NAME = 'sp_generate_semester_result'
UNION ALL
SELECT 3, SUBSTRING(ROUTINE_DEFINITION, 401, 200)
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = DATABASE()
AND ROUTINE_NAME = 'sp_generate_semester_result'
UNION ALL
SELECT 4, SUBSTRING(ROUTINE_DEFINITION, 601, 200)
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = DATABASE()
AND ROUTINE_NAME = 'sp_generate_semester_result'
UNION ALL
SELECT 5, SUBSTRING(ROUTINE_DEFINITION, 801, 200)
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = DATABASE()
AND ROUTINE_NAME = 'sp_generate_semester_result';
SELECT exam_id, course_id, semester_id,
       exam_name, exam_type
FROM exams;
SELECT course_id, subject_id,
       subject_name, semester_number
FROM subjects
ORDER BY course_id, semester_number, subject_id;

SELECT course_id, dept_id,
       COUNT(*) AS student_count
FROM students
GROUP BY course_id, dept_id;
SELECT
    s.student_id,
    s.roll_no,
    CONCAT(s.first_name, ' ', s.last_name) AS student_name,
    sub.subject_id,
    sub.subject_name,
    m.mark_id,
    m.total_marks,
    CASE
        WHEN m.mark_id IS NULL THEN 'MISSING MARK'
        ELSE 'MARK AVAILABLE'
    END AS mark_status
FROM students s
JOIN subjects sub
    ON sub.course_id = s.course_id
   AND sub.semester_number = 1
LEFT JOIN marks m
    ON m.student_id = s.student_id
   AND m.subject_id = sub.subject_id
   AND m.exam_id = 1
WHERE s.course_id = 1
ORDER BY s.student_id, sub.subject_id;

SELECT *
FROM result_error_log
WHERE exam_id = 1;
SELECT COUNT(*) AS total_students
FROM students;
SELECT
    student_id,
    roll_no,
    first_name,
    last_name
FROM students
ORDER BY student_id;
DELIMITER $$
CREATE PROCEDURE sp_batch_generate_semester_result(
    IN p_exam_id INT
)
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_student_id INT;
    DECLARE v_course_id INT;
    DECLARE v_semester_number INT;
    DECLARE v_missing_count INT DEFAULT 0;
    DECLARE v_missing_subjects VARCHAR(500);
    DECLARE v_processed INT DEFAULT 0;
    DECLARE v_success INT DEFAULT 0;
    DECLARE v_failed INT DEFAULT 0;
    DECLARE cur_students CURSOR FOR
        SELECT student_id
        FROM students
        WHERE course_id = v_course_id
        ORDER BY student_id
        LIMIT 500;
    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = 1;
    SELECT e.course_id, sem.semester_number
    INTO v_course_id, v_semester_number FROM exams e
    JOIN semesters sem ON e.semester_id = sem.semester_id
WHERE e.exam_id = p_exam_id;
OPEN cur_students;

student_loop: LOOP FETCH cur_students INTO v_student_id;
IF v_done = 1 THEN LEAVE student_loop;END IF;
SET v_processed = v_processed + 1;
SELECT COUNT(*),GROUP_CONCAT(CONCAT(sub.subject_id, ' - ', sub.subject_name)ORDER BY sub.subject_id SEPARATOR ', ')
INTO v_missing_count, v_missing_subjects
FROM subjects sub
WHERE sub.course_id = v_course_id AND sub.semester_number = v_semester_number
AND NOT EXISTS (SELECT 1FROM marks WHERE m.student_id = v_student_id
AND m.subject_id = sub.subject_id
AND m.exam_id = p_exam_id);IF v_missing_count > 0 THEN
INSERT INTO result_error_log(student_id, exam_id, error_message)VALUES(v_student_id,p_exam_id,
LEFT(
CONCAT('Missing subject marks: ',v_missing_subjects),500));
SET v_failed = v_failed + 1;
ELSE
UPDATE marks m
JOIN grade_scale g
ON m.total_marks BETWEEN
g.minimum_marks AND g.maximum_marks
SET
m.letter_grade = g.grade_name,
m.grade_point = g.grade_point,
m.result_status = g.result_status
WHERE m.student_id = v_student_id
AND m.exam_id = p_exam_id;
SET v_success = v_success + 1;
	END IF;
END LOOP;
CLOSE cur_students;
SELECT
v_processed AS processed_students,
v_success AS successful_students,
v_failed AS failed_students;
END$$
DELIMITER ;
CALL sp_batch_generate_semester_result(1);
SELECT
    error_id,
    student_id,
    exam_id,
    error_message,
    logged_at
FROM result_error_log
WHERE exam_id = 1
ORDER BY student_id;
-- =================================================
-- End of the project of student information
-- ===================================================  