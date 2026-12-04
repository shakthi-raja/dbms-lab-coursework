-- ==========================================================
-- DBMS LAB 6 - NESTED AND CORRELATED QUERIES
-- SMART HOSTEL MANAGEMENT SYSTEM - A CASE STUDY
-- SRN: <SRN>
-- FILE: Lab06_NestedCorrelated_Student_Copy.sql
-- ==========================================================
-- STUDENT COPY - DATABASE BUILD ONLY.
--
-- This file rebuilds the smart_hostel database and stops there. It gives
-- you the schema and the data that the 22 Lab 6 questions are written
-- against; you write the queries yourself.
--
-- STRUCTURE
--     PART 0 : Setup          drop and recreate an empty smart_hostel
--     PART 1 : Schema DDL     tables, keys, constraints, derived view
--     PART 2 : Sample data    579 rows across 11 tables
--     PART 3 : Verification   object, key and row counts
--
-- HOW TO USE THIS FILE
--   1. Run this file once. PART 3 must report 11 base tables, 1 view,
--      12 foreign keys and the row counts listed there. If it does not,
--      do not start the questions - rebuild first.
--   2. Write your answers in a separate file, one query per question,
--      each preceded by a comment giving its number, for example
--      -- Task 1.1
--   3. Name that file <SRN>_NestedCorrelated_Lab06.sql and submit it
--      with the PDF of your screenshots.
--
-- Select the database with USE smart_hostel; before you begin. Lab 6
-- adds no tables and changes no data.
--
-- WARNING: PART 0 DESTROYS the smart_hostel database and everything in
-- it. That is its purpose. Do not run this file against a database whose
-- contents you want to keep.
--
-- The schema in PART 1 is the Lab 03 schema exactly as Lab 03 Task 2.1
-- creates it. A student comparing SHOW CREATE TABLE against the Lab 03
-- DDL must find no difference.
--
-- Before running, set the client prompt so that the SRN and the active
-- database appear on every input line:   prompt (\U) [\d] >
-- ==========================================================


-- ==========================================================
-- PART 0 : SETUP - START FROM AN EMPTY DATABASE
-- ==========================================================

DROP DATABASE IF EXISTS smart_hostel;

CREATE DATABASE smart_hostel;

USE smart_hostel;

SELECT DATABASE() AS Active_Database;


-- ==========================================================
-- PART 1 : SCHEMA DDL - TABLES, KEYS, CONSTRAINTS, DERIVED VIEW
-- Every constraint is named (pk_, fk_, uq_, chk_) so that it can be
-- dropped by name later, as Lab 03 Task 2.1 requires.
-- ==========================================================

-- ------------------------------------------------------------
-- 1.1 HOSTEL
-- ------------------------------------------------------------
CREATE TABLE HOSTEL (
    Hostel_ID    VARCHAR(10)  NOT NULL,
    Hostel_Name  VARCHAR(50)  NOT NULL,
    Location     VARCHAR(100) NOT NULL,
    Capacity     INT          NOT NULL DEFAULT 0,

    CONSTRAINT pk_hostel            PRIMARY KEY (Hostel_ID),
    CONSTRAINT chk_hostel_capacity  CHECK (Capacity >= 0)
);


-- ------------------------------------------------------------
-- 1.2 STAFF   (self-referencing SUPERVISES relationship)
-- ------------------------------------------------------------
CREATE TABLE STAFF (
    Staff_ID       VARCHAR(10)   NOT NULL,
    Name           VARCHAR(60)   NOT NULL,
    Salary         DECIMAL(10,2) NOT NULL,
    Designation    VARCHAR(40)   NOT NULL DEFAULT 'Support Staff',
    Hostel_ID      VARCHAR(10)   NOT NULL,
    Supervisor_ID  VARCHAR(10)   NULL,

    CONSTRAINT pk_staff         PRIMARY KEY (Staff_ID),
    CONSTRAINT chk_staff_salary CHECK (Salary > 0)
);


-- ------------------------------------------------------------
-- 1.3 ROOM   (weak entity identified by HOSTEL)
-- ------------------------------------------------------------
CREATE TABLE ROOM (
    Hostel_ID    VARCHAR(10) NOT NULL,
    Room_Number  VARCHAR(10) NOT NULL,
    Floor        INT         NOT NULL DEFAULT 0,

    CONSTRAINT pk_room PRIMARY KEY (Hostel_ID, Room_Number)
);


-- ------------------------------------------------------------
-- 1.4 BED   
-- ------------------------------------------------------------
CREATE TABLE BED (
    Hostel_ID     VARCHAR(10) NOT NULL,
    Room_Number   VARCHAR(10) NOT NULL,
    Bed_Number    VARCHAR(5)  NOT NULL,
    Availability  CHAR(1)     NOT NULL DEFAULT 'Y',

    CONSTRAINT pk_bed                PRIMARY KEY (Hostel_ID, Room_Number, Bed_Number),
    CONSTRAINT chk_bed_availability  CHECK (Availability IN ('Y','N'))
);


-- ------------------------------------------------------------
-- 1.5 STUDENT
-- ------------------------------------------------------------
CREATE TABLE STUDENT (
    Student_ID     VARCHAR(12) NOT NULL,
    First_Name     VARCHAR(30) NOT NULL,
    Middle_Name    VARCHAR(30) NULL,
    Last_Name      VARCHAR(30) NOT NULL,
    Gender         CHAR(1)     NOT NULL,
    Date_of_Birth  DATE        NOT NULL,
    Email_Address  VARCHAR(60) NOT NULL,

    CONSTRAINT pk_student       PRIMARY KEY (Student_ID),
    CONSTRAINT uq_student_email UNIQUE (Email_Address)
);


-- ------------------------------------------------------------
-- 1.6 STUDENT_PHONE   (multivalued attribute of STUDENT)
-- ------------------------------------------------------------
CREATE TABLE STUDENT_PHONE (
    Student_ID    VARCHAR(12) NOT NULL,
    Phone_Number  VARCHAR(15) NOT NULL,

    CONSTRAINT pk_student_phone PRIMARY KEY (Student_ID, Phone_Number)
);


-- ------------------------------------------------------------
-- 1.7 FACILITY
-- ------------------------------------------------------------
CREATE TABLE FACILITY (
    Facility_ID      VARCHAR(10) NOT NULL,
    Facility_Name    VARCHAR(50) NOT NULL,
    Operating_Hours  VARCHAR(40) NOT NULL DEFAULT '24x7',
    Hostel_ID        VARCHAR(10) NOT NULL,

    CONSTRAINT pk_facility PRIMARY KEY (Facility_ID)
);


-- ------------------------------------------------------------
-- 1.8 USES   (M:N relationship between STUDENT and FACILITY)
-- ------------------------------------------------------------
CREATE TABLE USES (
    Student_ID   VARCHAR(12) NOT NULL,
    Facility_ID  VARCHAR(10) NOT NULL,

    CONSTRAINT pk_uses PRIMARY KEY (Student_ID, Facility_ID)
);


-- ------------------------------------------------------------
-- 1.9 ALLOCATE   (STUDENT allocated to a ROOM of a HOSTEL)
-- ------------------------------------------------------------
CREATE TABLE ALLOCATE (
    Hostel_ID        VARCHAR(10) NOT NULL,
    Room_Number      VARCHAR(10) NOT NULL,
    Student_ID       VARCHAR(12) NOT NULL,
    Allocation_Date  DATE        NOT NULL,
    Check_in_Date    DATE        NULL,
    Check_out_Date   DATE        NULL,

    CONSTRAINT pk_allocate PRIMARY KEY (Hostel_ID, Room_Number, Student_ID),
    CONSTRAINT chk_allocate_dates
        CHECK (Check_out_Date IS NULL
               OR Check_in_Date IS NULL
               OR Check_out_Date >= Check_in_Date)
);


-- ------------------------------------------------------------
-- 1.10 PAYMENT
-- ------------------------------------------------------------
CREATE TABLE PAYMENT (
    Payment_ID    VARCHAR(12)   NOT NULL,
    Amount        DECIMAL(10,2) NOT NULL,
    Payment_Type  VARCHAR(20)   NOT NULL DEFAULT 'ONLINE',
    Payment_Date  DATE          NOT NULL,
    Student_ID    VARCHAR(12)   NOT NULL,

    CONSTRAINT pk_payment          PRIMARY KEY (Payment_ID),
    CONSTRAINT chk_payment_amount  CHECK (Amount > 0)
);


-- ------------------------------------------------------------
-- 1.11 RECEIPT   (at most one receipt per payment)
-- ------------------------------------------------------------
CREATE TABLE RECEIPT (
    Receipt_ID    VARCHAR(12) NOT NULL,
    Receipt_Date  DATE        NOT NULL,
    Payment_ID    VARCHAR(12) NOT NULL,

    CONSTRAINT pk_receipt          PRIMARY KEY (Receipt_ID),
    CONSTRAINT uq_receipt_payment  UNIQUE (Payment_ID)
);


-- ============================================================
-- 2. FOREIGN KEYS
-- One foreign key and ONE referential action per statement, which
-- is what Lab 03 Task 2.1 asks for and what the Lab 03 DDL itself
-- declares. Do not add a second action here: a student's
-- SHOW CREATE TABLE must match this reference exactly.
-- ============================================================

ALTER TABLE STAFF
    ADD CONSTRAINT fk_staff_hostel FOREIGN KEY (Hostel_ID)
        REFERENCES HOSTEL (Hostel_ID)
        ON UPDATE CASCADE;

ALTER TABLE STAFF
    ADD CONSTRAINT fk_staff_supervisor FOREIGN KEY (Supervisor_ID)
        REFERENCES STAFF (Staff_ID)
        ON DELETE SET NULL;

ALTER TABLE ROOM
    ADD CONSTRAINT fk_room_hostel FOREIGN KEY (Hostel_ID)
        REFERENCES HOSTEL (Hostel_ID)
        ON DELETE CASCADE;

ALTER TABLE BED
    ADD CONSTRAINT fk_bed_room FOREIGN KEY (Hostel_ID, Room_Number)
        REFERENCES ROOM (Hostel_ID, Room_Number)
        ON DELETE CASCADE;

ALTER TABLE STUDENT_PHONE
    ADD CONSTRAINT fk_phone_student FOREIGN KEY (Student_ID)
        REFERENCES STUDENT (Student_ID)
        ON DELETE CASCADE;

ALTER TABLE FACILITY
    ADD CONSTRAINT fk_facility_hostel FOREIGN KEY (Hostel_ID)
        REFERENCES HOSTEL (Hostel_ID)
        ON DELETE CASCADE;

ALTER TABLE USES
    ADD CONSTRAINT fk_uses_student FOREIGN KEY (Student_ID)
        REFERENCES STUDENT (Student_ID)
        ON DELETE CASCADE;

ALTER TABLE USES
    ADD CONSTRAINT fk_uses_facility FOREIGN KEY (Facility_ID)
        REFERENCES FACILITY (Facility_ID)
        ON DELETE CASCADE;

ALTER TABLE ALLOCATE
    ADD CONSTRAINT fk_allocate_room FOREIGN KEY (Hostel_ID, Room_Number)
        REFERENCES ROOM (Hostel_ID, Room_Number)
        ON DELETE CASCADE;

ALTER TABLE ALLOCATE
    ADD CONSTRAINT fk_allocate_student FOREIGN KEY (Student_ID)
        REFERENCES STUDENT (Student_ID)
        ON DELETE CASCADE;

ALTER TABLE PAYMENT
    ADD CONSTRAINT fk_payment_student FOREIGN KEY (Student_ID)
        REFERENCES STUDENT (Student_ID)
        ON DELETE CASCADE;

ALTER TABLE RECEIPT
    ADD CONSTRAINT fk_receipt_payment FOREIGN KEY (Payment_ID)
        REFERENCES PAYMENT (Payment_ID)
        ON DELETE CASCADE;


-- ==========================================================
-- PART 2 : SAMPLE DATA
-- 5 hostels, 25 staff, 30 rooms, 120 beds, 60 students, 61 phone numbers,
-- 16 facilities, 92 facility usages, 50 allocations, 60 payments and
-- 60 receipts - 579 rows in total.
--
-- Two properties of the data are deliberate and are relied on by the
-- Lab 6 exercises:
--   * students S051-S060 have no payment and no room allocation, which
--     is what makes the NOT IN and NOT EXISTS exercises return rows;
--   * ten students (S001, S005, S011, S015, S021, S025, S031, S035,
--     S041, S045) have made two payments each, which is what makes the
--     correlated-count exercises return rows.
-- ==========================================================

-- ============================================================
-- 1. HOSTEL DATA
-- ============================================================

INSERT INTO HOSTEL
(Hostel_ID, Hostel_Name, Location, Capacity)
VALUES
('H001', 'A Block',       'RR Campus',       120),
('H002', 'B Block',       'RR Campus',       150),
('H003', 'C Block',       'Electronic City', 100),
('H004', 'D Block',       'Banashankari',     180),
('H005', 'E Block',       'RR Campus',        80);


-- ============================================================
-- 2. STAFF DATA
-- ============================================================

INSERT INTO STAFF
(Staff_ID, Name, Salary, Designation, Hostel_ID, Supervisor_ID)
VALUES
('ST001', 'Ramesh Kumar',     45000, 'Manager',       'H001', NULL),
('ST002', 'Suresh Rao',       32000, 'Warden',        'H001', 'ST001'),
('ST003', 'Anita Sharma',     28000, 'Security',      'H001', 'ST001'),
('ST004', 'Mahesh Babu',      25000, 'Cleaner',       'H001', 'ST002'),
('ST005', 'Priya Nair',       27000, 'Support Staff', 'H001', 'ST002'),

('ST006', 'Kiran Singh',      48000, 'Manager',       'H002', NULL),
('ST007', 'Lakshmi Devi',     35000, 'Warden',        'H002', 'ST006'),
('ST008', 'Ravi Teja',        29000, 'Security',      'H002', 'ST006'),
('ST009', 'Sunil Kumar',      24000, 'Cleaner',       'H002', 'ST007'),
('ST010', 'Meena Rao',        30000, 'Support Staff', 'H002', 'ST007'),

('ST011', 'Arun Prakash',     42000, 'Manager',       'H003', NULL),
('ST012', 'Deepa Menon',      33000, 'Warden',        'H003', 'ST011'),
('ST013', 'Vijay Kumar',      27500, 'Security',      'H003', 'ST011'),
('ST014', 'Geetha Rao',       23000, 'Cleaner',       'H003', 'ST012'),
('ST015', 'Naveen Raj',       26000, 'Support Staff', 'H003', 'ST012'),

('ST016', 'Mohan Das',        52000, 'Manager',       'H004', NULL),
('ST017', 'Shalini Rao',      36000, 'Warden',        'H004', 'ST016'),
('ST018', 'Rohit Sharma',     31000, 'Security',      'H004', 'ST016'),
('ST019', 'Pooja Nair',       24500, 'Cleaner',       'H004', 'ST017'),
('ST020', 'Ganesh Kumar',     28000, 'Support Staff', 'H004', 'ST017'),

('ST021', 'Harish Rao',       40000, 'Manager',       'H005', NULL),
('ST022', 'Swathi Reddy',     31000, 'Warden',        'H005', 'ST021'),
('ST023', 'Ajay Kumar',       27000, 'Security',      'H005', 'ST021'),
('ST024', 'Rekha Sharma',     22000, 'Cleaner',       'H005', 'ST022'),
('ST025', 'Manoj Das',        25000, 'Support Staff', 'H005', 'ST022');


-- ============================================================
-- 3. ROOM DATA
-- ============================================================

INSERT INTO ROOM
(Hostel_ID, Room_Number, Floor)
VALUES
('H001','101',1),
('H001','102',1),
('H001','103',1),
('H001','201',2),
('H001','202',2),
('H001','203',2),

('H002','101',1),
('H002','102',1),
('H002','103',1),
('H002','104',1),
('H002','201',2),
('H002','202',2),

('H003','101',1),
('H003','102',1),
('H003','201',2),
('H003','202',2),
('H003','301',3),
('H003','302',3),

('H004','101',1),
('H004','102',1),
('H004','103',1),
('H004','201',2),
('H004','202',2),
('H004','203',2),

('H005','101',1),
('H005','102',1),
('H005','201',2),
('H005','202',2),
('H005','301',3),
('H005','302',3);


-- ============================================================
-- 4. BED DATA
-- ============================================================

INSERT INTO BED
(Hostel_ID, Room_Number, Bed_Number, Availability)
VALUES

('H001','101','B1','N'),
('H001','101','B2','N'),
('H001','101','B3','N'),
('H001','101','B4','Y'),

('H001','102','B1','N'),
('H001','102','B2','N'),
('H001','102','B3','Y'),
('H001','102','B4','Y'),

('H001','103','B1','N'),
('H001','103','B2','N'),
('H001','103','B3','Y'),
('H001','103','B4','Y'),

('H001','201','B1','N'),
('H001','201','B2','N'),
('H001','201','B3','Y'),
('H001','201','B4','Y'),

('H001','202','B1','N'),
('H001','202','B2','N'),
('H001','202','B3','Y'),
('H001','202','B4','Y'),

('H001','203','B1','N'),
('H001','203','B2','Y'),
('H001','203','B3','Y'),
('H001','203','B4','Y'),


('H002','101','B1','N'),
('H002','101','B2','N'),
('H002','101','B3','N'),
('H002','101','B4','Y'),

('H002','102','B1','N'),
('H002','102','B2','N'),
('H002','102','B3','Y'),
('H002','102','B4','Y'),

('H002','103','B1','N'),
('H002','103','B2','N'),
('H002','103','B3','N'),
('H002','103','B4','Y'),

('H002','104','B1','N'),
('H002','104','B2','Y'),
('H002','104','B3','Y'),
('H002','104','B4','Y'),

('H002','201','B1','N'),
('H002','201','B2','N'),
('H002','201','B3','Y'),
('H002','201','B4','Y'),

('H002','202','B1','N'),
('H002','202','B2','N'),
('H002','202','B3','Y'),
('H002','202','B4','Y'),


('H003','101','B1','N'),
('H003','101','B2','N'),
('H003','101','B3','Y'),
('H003','101','B4','Y'),

('H003','102','B1','N'),
('H003','102','B2','Y'),
('H003','102','B3','Y'),
('H003','102','B4','Y'),

('H003','201','B1','N'),
('H003','201','B2','N'),
('H003','201','B3','Y'),
('H003','201','B4','Y'),

('H003','202','B1','N'),
('H003','202','B2','N'),
('H003','202','B3','Y'),
('H003','202','B4','Y'),

('H003','301','B1','N'),
('H003','301','B2','N'),
('H003','301','B3','Y'),
('H003','301','B4','Y'),

('H003','302','B1','N'),
('H003','302','B2','Y'),
('H003','302','B3','Y'),
('H003','302','B4','Y'),


('H004','101','B1','N'),
('H004','101','B2','N'),
('H004','101','B3','N'),
('H004','101','B4','Y'),

('H004','102','B1','N'),
('H004','102','B2','N'),
('H004','102','B3','Y'),
('H004','102','B4','Y'),

('H004','103','B1','N'),
('H004','103','B2','N'),
('H004','103','B3','Y'),
('H004','103','B4','Y'),

('H004','201','B1','N'),
('H004','201','B2','N'),
('H004','201','B3','N'),
('H004','201','B4','Y'),

('H004','202','B1','N'),
('H004','202','B2','N'),
('H004','202','B3','Y'),
('H004','202','B4','Y'),

('H004','203','B1','N'),
('H004','203','B2','Y'),
('H004','203','B3','Y'),
('H004','203','B4','Y'),


('H005','101','B1','N'),
('H005','101','B2','N'),
('H005','101','B3','Y'),
('H005','101','B4','Y'),

('H005','102','B1','N'),
('H005','102','B2','Y'),
('H005','102','B3','Y'),
('H005','102','B4','Y'),

('H005','201','B1','N'),
('H005','201','B2','N'),
('H005','201','B3','Y'),
('H005','201','B4','Y'),

('H005','202','B1','N'),
('H005','202','B2','Y'),
('H005','202','B3','Y'),
('H005','202','B4','Y'),

('H005','301','B1','N'),
('H005','301','B2','N'),
('H005','301','B3','Y'),
('H005','301','B4','Y'),

('H005','302','B1','N'),
('H005','302','B2','Y'),
('H005','302','B3','Y'),
('H005','302','B4','Y');


-- ============================================================
-- 5. STUDENT DATA
-- ============================================================

INSERT INTO STUDENT
(Student_ID, First_Name, Middle_Name, Last_Name, Gender, Date_of_Birth, Email_Address)
VALUES
('S001','Aarav',NULL,'Sharma','M','2004-01-15','aarav.sharma@email.com'),
('S002','Ananya','R','Rao','F','2004-03-22','ananya.rao@email.com'),
('S003','Rahul',NULL,'Kumar','M','2003-07-11','rahul.kumar@email.com'),
('S004','Priya','S','Nair','F','2004-09-18','priya.nair@email.com'),
('S005','Arjun',NULL,'Reddy','M','2003-12-05','arjun.reddy@email.com'),
('S006','Sneha','M','Patel','F','2004-05-27','sneha.patel@email.com'),
('S007','Rohan',NULL,'Das','M','2003-11-09','rohan.das@email.com'),
('S008','Ishita','K','Menon','F','2004-02-14','ishita.menon@email.com'),
('S009','Vikram',NULL,'Singh','M','2003-06-20','vikram.singh@email.com'),
('S010','Kavya','P','Iyer','F','2004-08-30','kavya.iyer@email.com'),

('S011','Rohan',NULL,'Mehta','M','2003-04-17','rohan.mehta@email.com'),
('S012','Meera','N','Rao','F','2004-10-12','meera.rao@email.com'),
('S013','Karan',NULL,'Joshi','M','2003-01-25','karan.joshi@email.com'),
('S014','Divya','R','Krishnan','F','2004-06-08','divya.krishnan@email.com'),
('S015','Nikhil',NULL,'Verma','M','2003-09-21','nikhil.verma@email.com'),
('S016','Deepti','S','Reddy','F','2004-11-03','pooja.reddy@email.com'),
('S017','Siddharth',NULL,'Nair','M','2003-05-19','siddharth.nair@email.com'),
('S018','Aishwarya','K','Sharma','F','2004-01-31','aishwarya.sharma@email.com'),
('S019','Manish',NULL,'Gupta','M','2003-08-16','manish.gupta@email.com'),
('S020','Riya','M','Patel','F','2004-04-04','riya.patel@email.com'),

('S021','Varun',NULL,'Kumar','M','2003-12-19','varun.kumar@email.com'),
('S022','Neha','P','Singh','F','2004-07-07','neha.singh@email.com'),
('S023','Abhishek',NULL,'Rao','M','2003-03-13','abhishek.rao@email.com'),
('S024','Tanvi','R','Sharma','F','2004-09-25','tanvi.shah@email.com'),
('S025','Akash',NULL,'Menon','M','2003-10-01','akash.menon@email.com'),
('S026','Shreya','N','Iyer','F','2004-02-27','shreya.iyer@email.com'),
('S027','Yash',NULL,'Sharma','M','2003-06-12','yash.joshi@email.com'),
('S028','Nandini','K','Das','F','2004-08-19','nandini.das@email.com'),
('S029','Harsh',NULL,'Verma','M','2003-11-28','harsh.verma@email.com'),
('S030','Manya','S','Gupta','F','2004-05-06','manya.gupta@email.com'),

('S031','Dev',NULL,'Reddy','M','2003-01-18','dev.reddy@email.com'),
('S032','Simran','P','Nair','F','2004-03-09','simran.nair@email.com'),
('S033','Rishabh',NULL,'Sharma','M','2003-07-24','rishabh.sharma@email.com'),
('S034','Akshara','M','Rao','F','2004-10-28','akshara.rao@email.com'),
('S035','Varsha','K','Kumar','F','2004-12-14','varsha.kumar@email.com'),
('S036','Mohit',NULL,'Patel','M','2003-04-29','mohit.patel@email.com'),
('S037','Sanya','R','Singh','F','2004-06-17','sanya.singh@email.com'),
('S038','Anirudh',NULL,'Shetty','M','2003-09-05','anirudh.shah@email.com'),
('S039','Lavanya','N','Menon','F','2004-01-09','lavanya.menon@email.com'),
('S040','Aman',NULL,'Iyer','M','2003-08-23','aman.iyer@email.com'),

('S041','Diya','P','Rao','F','2004-02-11','diya.rao@email.com'),
('S042','Karthik',NULL,'Sharma','M','2003-05-30','karthik.sharma@email.com'),
('S043','Sakshi','M','Nair','F','2004-07-15','sakshi.nair@email.com'),
('S044','Rajat',NULL,'Kumar','M','2003-10-22','rajat.kumar@email.com'),
('S045','Ira','K','Patel','F','2004-11-17','ira.patel@email.com'),
('S046','Sahil',NULL,'Reddy','M','2003-03-04','sahil.reddy@email.com'),
('S047','Mihika','R','Gupta','F','2004-09-08','mihika.gupta@email.com'),
('S048','Aryan',NULL,'Verma','M','2003-12-26','aryan.verma@email.com'),
('S049','Nisha','P','Das','F','2004-04-16','nisha.das@email.com'),
('S050','Raghav',NULL,'Menon','M','2003-06-03','raghav.menon@email.com'),

('S051','Aditi','S','Joseph','F','2004-08-11','aditi.rao@email.com'),
('S052','Krishna',NULL,'Patel','M','2003-02-20','krishna.shah@email.com'),
('S053','Muskan','N','Singh','F','2004-05-12','muskan.singh@email.com'),
('S054','Dhruv',NULL,'Iyer','M','2003-11-06','dhruv.iyer@email.com'),
('S055','Ritika','K','Sharma','F','2004-01-28','ritika.sharma@email.com'),
('S056','Sameer',NULL,'Nair','M','2003-07-29','sameer.nair@email.com'),
('S057','Bhavana','R','Singh','F','2004-10-06','bhavana.reddy@email.com'),
('S058','Tarun',NULL,'Kumar','M','2003-09-14','tarun.kumar@email.com'),
('S059','Ishaan','P','Patel','M','2004-03-17','ishaan.patel@email.com'),
('S060','Rhea','M','Gupta','F','2004-06-25','rhea.gupta@email.com');


-- ============================================================
-- 6. STUDENT PHONE NUMBERS
-- ============================================================

INSERT INTO STUDENT_PHONE
(Student_ID, Phone_Number)
VALUES
('S001','9000000001'),
('S001','9111111111'),
('S002','9000000002'),
('S003','9000000003'),
('S004','9000000004'),
('S005','9000000005'),
('S006','9000000006'),
('S007','9000000007'),
('S008','9000000008'),
('S009','9000000009'),
('S010','9000000010'),

('S011','9000000011'),
('S012','9000000012'),
('S013','9000000013'),
('S014','9000000014'),
('S015','9000000015'),
('S016','9000000016'),
('S017','9000000017'),
('S018','9000000018'),
('S019','9000000019'),
('S020','9000000020'),

('S021','9000000021'),
('S022','9000000022'),
('S023','9000000023'),
('S024','9000000024'),
('S025','9000000025'),
('S026','9000000026'),
('S027','9000000027'),
('S028','9000000028'),
('S029','9000000029'),
('S030','9000000030'),

('S031','9000000031'),
('S032','9000000032'),
('S033','9000000033'),
('S034','9000000034'),
('S035','9000000035'),
('S036','9000000036'),
('S037','9000000037'),
('S038','9000000038'),
('S039','9000000039'),
('S040','9000000040'),

('S041','9000000041'),
('S042','9000000042'),
('S043','9000000043'),
('S044','9000000044'),
('S045','9000000045'),
('S046','9000000046'),
('S047','9000000047'),
('S048','9000000048'),
('S049','9000000049'),
('S050','9000000050'),

('S051','9000000051'),
('S052','9000000052'),
('S053','9000000053'),
('S054','9000000054'),
('S055','9000000055'),
('S056','9000000056'),
('S057','9000000057'),
('S058','9000000058'),
('S059','9000000059'),
('S060','9000000060');


-- ============================================================
-- 7. FACILITY DATA
-- ============================================================

INSERT INTO FACILITY
(Facility_ID, Facility_Name, Operating_Hours, Hostel_ID)
VALUES
('F001','Gym','06:00-22:00','H001'),
('F002','Library','08:00-22:00','H001'),
('F003','Laundry','07:00-21:00','H001'),

('F004','Gym','06:00-23:00','H002'),
('F005','Cafeteria','07:00-22:00','H002'),
('F006','Computer Lab','09:00-21:00','H002'),

('F007','Library','08:00-20:00','H003'),
('F008','Gym','06:00-22:00','H003'),
('F009','Common Room','10:00-23:00','H003'),

('F010','Gym','05:00-23:00','H004'),
('F011','Swimming Pool','06:00-20:00','H004'),
('F012','Laundry','07:00-21:00','H004'),
('F013','Library','08:00-22:00','H004'),

('F014','Cafeteria','07:00-22:00','H005'),
('F015','Library','08:00-21:00','H005'),
('F016','Gym','06:00-22:00','H005');


-- ============================================================
-- 8. FACILITY USAGE
-- ============================================================

INSERT INTO USES
(Student_ID, Facility_ID)
VALUES

('S001','F001'),
('S001','F002'),
('S001','F003'),

('S002','F001'),
('S002','F002'),

('S003','F001'),

('S004','F002'),
('S004','F003'),

('S005','F001'),
('S005','F002'),
('S005','F003'),

('S006','F001'),

('S007','F002'),
('S007','F003'),

('S008','F001'),
('S008','F002'),

('S009','F001'),
('S009','F003'),

('S010','F002'),

('S011','F004'),
('S011','F005'),
('S011','F006'),

('S012','F004'),
('S012','F005'),

('S013','F004'),

('S014','F005'),
('S014','F006'),

('S015','F004'),
('S015','F005'),
('S015','F006'),

('S016','F004'),

('S017','F005'),
('S017','F006'),

('S018','F004'),
('S018','F005'),

('S019','F004'),
('S019','F006'),

('S020','F005'),

('S021','F007'),
('S021','F008'),
('S021','F009'),

('S022','F007'),
('S022','F008'),

('S023','F007'),

('S024','F008'),
('S024','F009'),

('S025','F007'),
('S025','F008'),
('S025','F009'),

('S026','F008'),

('S027','F007'),
('S027','F009'),

('S028','F008'),
('S028','F009'),

('S029','F007'),
('S029','F008'),

('S030','F009'),

('S031','F010'),
('S031','F011'),
('S031','F013'),

('S032','F010'),
('S032','F012'),

('S033','F010'),

('S034','F011'),
('S034','F013'),

('S035','F010'),
('S035','F011'),
('S035','F012'),

('S036','F010'),

('S037','F012'),
('S037','F013'),

('S038','F010'),
('S038','F011'),

('S039','F013'),

('S040','F011'),

('S041','F014'),
('S041','F015'),

('S042','F014'),
('S042','F016'),

('S043','F015'),

('S044','F014'),
('S044','F015'),
('S044','F016'),

('S045','F016'),

('S046','F014'),

('S047','F015'),
('S047','F016'),

('S048','F014'),
('S048','F015'),

('S049','F015'),

('S050','F014'),
('S050','F016');


-- ============================================================
-- 11. ALLOCATE DATA (room allocations)
-- ============================================================

INSERT INTO ALLOCATE
(Hostel_ID, Room_Number, Student_ID, Allocation_Date, Check_in_Date, Check_out_Date)
VALUES

('H001','101','S001','2025-07-01','2025-07-05',NULL),
('H001','101','S002','2025-07-01','2025-07-05',NULL),
('H001','101','S003','2025-07-01','2025-07-05',NULL),

('H001','102','S004','2025-07-01','2025-07-05',NULL),
('H001','102','S005','2025-07-01','2025-07-05',NULL),
('H001','102','S006','2025-07-01','2025-07-05',NULL),

('H001','103','S007','2025-07-01','2025-07-05',NULL),
('H001','103','S008','2025-07-01','2025-07-05',NULL),
('H001','103','S009','2025-07-01','2025-07-05',NULL),

('H001','201','S010','2025-07-01','2025-07-05',NULL),

('H002','101','S011','2025-07-02','2025-07-06',NULL),
('H002','101','S012','2025-07-02','2025-07-06',NULL),
('H002','101','S013','2025-07-02','2025-07-06',NULL),

('H002','102','S014','2025-07-02','2025-07-06',NULL),
('H002','102','S015','2025-07-02','2025-07-06',NULL),
('H002','102','S016','2025-07-02','2025-07-06',NULL),

('H002','103','S017','2025-07-02','2025-07-06',NULL),
('H002','103','S018','2025-07-02','2025-07-06',NULL),
('H002','103','S019','2025-07-02','2025-07-06',NULL),

('H002','104','S020','2025-07-02','2025-07-06',NULL),

('H003','101','S021','2025-07-03','2025-07-07',NULL),
('H003','101','S022','2025-07-03','2025-07-07',NULL),

('H003','102','S023','2025-07-03','2025-07-07',NULL),
('H003','102','S024','2025-07-03','2025-07-07',NULL),

('H003','201','S025','2025-07-03','2025-07-07',NULL),
('H003','201','S026','2025-07-03','2025-07-07',NULL),

('H003','202','S027','2025-07-03','2025-07-07',NULL),
('H003','202','S028','2025-07-03','2025-07-07',NULL),

('H003','301','S029','2025-07-03','2025-07-07',NULL),
('H003','301','S030','2025-07-03','2025-07-07',NULL),

('H004','101','S031','2025-07-04','2025-07-08',NULL),
('H004','101','S032','2025-07-04','2025-07-08',NULL),
('H004','101','S033','2025-07-04','2025-07-08',NULL),

('H004','102','S034','2025-07-04','2025-07-08',NULL),
('H004','102','S035','2025-07-04','2025-07-08',NULL),
('H004','102','S036','2025-07-04','2025-07-08',NULL),

('H004','103','S037','2025-07-04','2025-07-08',NULL),
('H004','103','S038','2025-07-04','2025-07-08',NULL),
('H004','103','S039','2025-07-04','2025-07-08',NULL),

('H004','201','S040','2025-07-04','2025-07-08',NULL),

('H005','101','S041','2025-07-05','2025-07-09',NULL),
('H005','101','S042','2025-07-05','2025-07-09',NULL),

('H005','102','S043','2025-07-05','2025-07-09',NULL),
('H005','102','S044','2025-07-05','2025-07-09',NULL),

('H005','201','S045','2025-07-05','2025-07-09',NULL),
('H005','201','S046','2025-07-05','2025-07-09',NULL),

('H005','202','S047','2025-07-05','2025-07-09',NULL),
('H005','202','S048','2025-07-05','2025-07-09',NULL),

('H005','301','S049','2025-07-05','2025-07-09',NULL),
('H005','301','S050','2025-07-05','2025-07-09',NULL);


-- ============================================================
-- 10. PAYMENT DATA
-- ============================================================

INSERT INTO PAYMENT
(Payment_ID, Amount, Payment_Type, Payment_Date, Student_ID)
VALUES

('P001',25000,'ONLINE','2025-07-10','S001'),
('P002',28000,'UPI','2025-07-11','S002'),
('P003',22000,'ONLINE','2025-07-12','S003'),
('P004',30000,'CARD','2025-07-12','S004'),
('P005',27000,'UPI','2025-07-13','S005'),
('P006',24000,'ONLINE','2025-07-13','S006'),
('P007',32000,'CARD','2025-07-14','S007'),
('P008',26000,'UPI','2025-07-14','S008'),
('P009',21000,'ONLINE','2025-07-15','S009'),
('P010',35000,'CARD','2025-07-15','S010'),

('P011',40000,'ONLINE','2025-07-16','S011'),
('P012',18000,'UPI','2025-07-16','S012'),
('P013',29000,'CARD','2025-07-17','S013'),
('P014',23000,'ONLINE','2025-07-17','S014'),
('P015',45000,'UPI','2025-07-18','S015'),
('P016',20000,'CARD','2025-07-18','S016'),
('P017',31000,'ONLINE','2025-07-19','S017'),
('P018',27000,'UPI','2025-07-19','S018'),
('P019',38000,'CARD','2025-07-20','S019'),
('P020',24000,'ONLINE','2025-07-20','S020'),

('P021',15000,'UPI','2025-07-21','S021'),
('P022',42000,'CARD','2025-07-21','S022'),
('P023',26000,'ONLINE','2025-07-22','S023'),
('P024',33000,'UPI','2025-07-22','S024'),
('P025',19000,'CARD','2025-07-23','S025'),
('P026',47000,'ONLINE','2025-07-23','S026'),
('P027',28000,'UPI','2025-07-24','S027'),
('P028',36000,'CARD','2025-07-24','S028'),
('P029',22000,'ONLINE','2025-07-25','S029'),
('P030',50000,'UPI','2025-07-25','S030'),

('P031',32000,'CARD','2025-07-26','S031'),
('P032',17000,'ONLINE','2025-07-26','S032'),
('P033',44000,'UPI','2025-07-27','S033'),
('P034',25000,'CARD','2025-07-27','S034'),
('P035',30000,'ONLINE','2025-07-28','S035'),
('P036',39000,'UPI','2025-07-28','S036'),
('P037',21000,'CARD','2025-07-29','S037'),
('P038',46000,'ONLINE','2025-07-29','S038'),
('P039',27000,'UPI','2025-07-30','S039'),
('P040',34000,'CARD','2025-07-30','S040'),

('P041',23000,'ONLINE','2025-08-01','S041'),
('P042',41000,'UPI','2025-08-01','S042'),
('P043',29000,'CARD','2025-08-02','S043'),
('P044',37000,'ONLINE','2025-08-02','S044'),
('P045',16000,'UPI','2025-08-03','S045'),
('P046',48000,'CARD','2025-08-03','S046'),
('P047',26000,'ONLINE','2025-08-04','S047'),
('P048',43000,'UPI','2025-08-04','S048'),
('P049',20000,'CARD','2025-08-05','S049'),
('P050',35000,'ONLINE','2025-08-05','S050'),

('P051',55000,'ONLINE','2025-08-06','S001'),
('P052',12000,'UPI','2025-08-06','S005'),
('P053',38000,'CARD','2025-08-07','S011'),
('P054',15000,'ONLINE','2025-08-07','S015'),
('P055',42000,'UPI','2025-08-08','S021'),
('P056',18000,'CARD','2025-08-08','S025'),
('P057',50000,'ONLINE','2025-08-09','S031'),
('P058',13000,'UPI','2025-08-09','S035'),
('P059',45000,'CARD','2025-08-10','S041'),
('P060',11000,'ONLINE','2025-08-10','S045');


-- ============================================================
-- 11. RECEIPT DATA
-- ============================================================

INSERT INTO RECEIPT
(Receipt_ID, Receipt_Date, Payment_ID)
VALUES
('R001','2025-07-10','P001'),
('R002','2025-07-11','P002'),
('R003','2025-07-12','P003'),
('R004','2025-07-12','P004'),
('R005','2025-07-13','P005'),
('R006','2025-07-13','P006'),
('R007','2025-07-14','P007'),
('R008','2025-07-14','P008'),
('R009','2025-07-15','P009'),
('R010','2025-07-15','P010'),

('R011','2025-07-16','P011'),
('R012','2025-07-16','P012'),
('R013','2025-07-17','P013'),
('R014','2025-07-17','P014'),
('R015','2025-07-18','P015'),
('R016','2025-07-18','P016'),
('R017','2025-07-19','P017'),
('R018','2025-07-19','P018'),
('R019','2025-07-20','P019'),
('R020','2025-07-20','P020'),

('R021','2025-07-21','P021'),
('R022','2025-07-21','P022'),
('R023','2025-07-22','P023'),
('R024','2025-07-22','P024'),
('R025','2025-07-23','P025'),
('R026','2025-07-23','P026'),
('R027','2025-07-24','P027'),
('R028','2025-07-24','P028'),
('R029','2025-07-25','P029'),
('R030','2025-07-25','P030'),

('R031','2025-07-26','P031'),
('R032','2025-07-26','P032'),
('R033','2025-07-27','P033'),
('R034','2025-07-27','P034'),
('R035','2025-07-28','P035'),
('R036','2025-07-28','P036'),
('R037','2025-07-29','P037'),
('R038','2025-07-29','P038'),
('R039','2025-07-30','P039'),
('R040','2025-07-30','P040'),

('R041','2025-08-01','P041'),
('R042','2025-08-01','P042'),
('R043','2025-08-02','P043'),
('R044','2025-08-02','P044'),
('R045','2025-08-03','P045'),
('R046','2025-08-03','P046'),
('R047','2025-08-04','P047'),
('R048','2025-08-04','P048'),
('R049','2025-08-05','P049'),
('R050','2025-08-05','P050'),

('R051','2025-08-06','P051'),
('R052','2025-08-06','P052'),
('R053','2025-08-07','P053'),
('R054','2025-08-07','P054'),
('R055','2025-08-08','P055'),
('R056','2025-08-08','P056'),
('R057','2025-08-09','P057'),
('R058','2025-08-09','P058'),
('R059','2025-08-10','P059'),
('R060','2025-08-10','P060');


-- ==========================================================
-- END OF Lab06_NestedCorrelated_Student_Copy.sql
-- The database is built. Write your 22 queries in a separate
-- file named <SRN>_NestedCorrelated_Lab06.sql.
-- ==========================================================
