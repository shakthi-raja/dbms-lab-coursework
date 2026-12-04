-- =============================================================
-- PES1UG25CS843 | DBMS Week 5 | Lab 04 - DML and Join Queries
-- Smart Hostel Management System - A Case Study
-- Platform: MySQL 8.0
-- =============================================================

-- Run this in the mysql client before starting (as per the lab):
-- PROMPT (PES1UG25CS843@\u) [\d]>

DROP DATABASE IF EXISTS hostel;
CREATE DATABASE hostel;
USE hostel;

-- =============================================================
-- TASK 1 : SCHEMA CREATION (11 TABLES)
-- =============================================================

CREATE TABLE HOSTEL (
    Hostel_ID    INT          NOT NULL,
    Hostel_Name  VARCHAR(50)  NOT NULL,
    Location     VARCHAR(100) NOT NULL,
    Capacity     INT          NOT NULL DEFAULT 0,
    CONSTRAINT pk_hostel PRIMARY KEY (Hostel_ID),
    CONSTRAINT chk_hostel_capacity CHECK (Capacity >= 0)
);

CREATE TABLE STAFF (
    Staff_ID       INT           NOT NULL,
    Staff_Name     VARCHAR(60)   NOT NULL,
    Salary         DECIMAL(10,2) NOT NULL,
    Designation    VARCHAR(40)   NOT NULL DEFAULT 'Support Staff',
    Hostel_ID      INT           NOT NULL,
    Supervisor_ID  INT           NULL,
    CONSTRAINT pk_staff PRIMARY KEY (Staff_ID),
    CONSTRAINT chk_staff_salary CHECK (Salary > 0),
    CONSTRAINT fk_staff_hostel FOREIGN KEY (Hostel_ID)
        REFERENCES HOSTEL (Hostel_ID),
    CONSTRAINT fk_staff_supervisor FOREIGN KEY (Supervisor_ID)
        REFERENCES STAFF (Staff_ID) ON DELETE SET NULL
);

CREATE TABLE ROOM (
    Hostel_ID    INT NOT NULL,
    Room_Number  INT NOT NULL,
    Floor        INT NOT NULL DEFAULT 0,
    CONSTRAINT pk_room PRIMARY KEY (Hostel_ID, Room_Number),
    CONSTRAINT fk_room_hostel FOREIGN KEY (Hostel_ID)
        REFERENCES HOSTEL (Hostel_ID) ON DELETE CASCADE
);

CREATE TABLE BED (
    Hostel_ID    INT NOT NULL,
    Room_Number  INT NOT NULL,
    Bed_Number   INT NOT NULL,
    Status       VARCHAR(10) NOT NULL DEFAULT 'Vacant',
    CONSTRAINT pk_bed PRIMARY KEY (Hostel_ID, Room_Number, Bed_Number),
    CONSTRAINT chk_bed_status CHECK (Status IN ('Occupied','Vacant')),
    CONSTRAINT fk_bed_room FOREIGN KEY (Hostel_ID, Room_Number)
        REFERENCES ROOM (Hostel_ID, Room_Number) ON DELETE CASCADE
);

CREATE TABLE STUDENT (
    Student_ID   INT         NOT NULL,
    First_Name   VARCHAR(30) NOT NULL,
    Middle_Name  VARCHAR(30) NULL,
    Last_Name    VARCHAR(30) NOT NULL,
    Gender       CHAR(1)     NOT NULL,
    DOB          DATE        NOT NULL,
    Email        VARCHAR(60) NOT NULL,
    CONSTRAINT pk_student PRIMARY KEY (Student_ID),
    CONSTRAINT uq_student_email UNIQUE (Email)
);

CREATE TABLE STUDENT_PHONE (
    Student_ID   INT         NOT NULL,
    Phone_Number VARCHAR(15) NOT NULL,
    CONSTRAINT pk_student_phone PRIMARY KEY (Student_ID, Phone_Number),
    CONSTRAINT fk_phone_student FOREIGN KEY (Student_ID)
        REFERENCES STUDENT (Student_ID) ON DELETE CASCADE
);

CREATE TABLE FACILITY (
    Facility_ID     INT         NOT NULL,
    Facility_Name   VARCHAR(50) NOT NULL,
    Operating_Hours VARCHAR(40) NOT NULL DEFAULT '24x7',
    Hostel_ID       INT         NOT NULL,
    CONSTRAINT pk_facility PRIMARY KEY (Facility_ID),
    CONSTRAINT fk_facility_hostel FOREIGN KEY (Hostel_ID)
        REFERENCES HOSTEL (Hostel_ID) ON DELETE CASCADE
);

CREATE TABLE USES (
    Student_ID  INT  NOT NULL,
    Facility_ID INT  NOT NULL,
    Usage_Date  DATE NOT NULL,
    CONSTRAINT pk_uses PRIMARY KEY (Student_ID, Facility_ID, Usage_Date),
    CONSTRAINT fk_uses_student FOREIGN KEY (Student_ID)
        REFERENCES STUDENT (Student_ID) ON DELETE CASCADE,
    CONSTRAINT fk_uses_facility FOREIGN KEY (Facility_ID)
        REFERENCES FACILITY (Facility_ID) ON DELETE CASCADE
);

CREATE TABLE ALLOCATION (
    Allocation_ID   INT  NOT NULL,
    Student_ID      INT  NOT NULL,
    Hostel_ID       INT  NOT NULL,
    Room_Number     INT  NOT NULL,
    Allocation_Date DATE NOT NULL,
    Check_in_Date   DATE NOT NULL,
    Check_out_Date  DATE NULL,
    CONSTRAINT pk_allocation PRIMARY KEY (Allocation_ID),
    CONSTRAINT fk_alloc_student FOREIGN KEY (Student_ID)
        REFERENCES STUDENT (Student_ID) ON DELETE CASCADE,
    CONSTRAINT fk_alloc_room FOREIGN KEY (Hostel_ID, Room_Number)
        REFERENCES ROOM (Hostel_ID, Room_Number) ON DELETE CASCADE
);

CREATE TABLE PAYMENT (
    Payment_ID   INT           NOT NULL,
    Student_ID   INT           NOT NULL,
    Payment_Date DATE          NOT NULL,
    Amount       DECIMAL(10,2) NOT NULL,
    Payment_Type VARCHAR(20)   NOT NULL,
    CONSTRAINT pk_payment PRIMARY KEY (Payment_ID),
    CONSTRAINT chk_payment_amount CHECK (Amount > 0),
    CONSTRAINT fk_payment_student FOREIGN KEY (Student_ID)
        REFERENCES STUDENT (Student_ID) ON DELETE CASCADE
);

CREATE TABLE RECEIPT (
    Receipt_ID   INT  NOT NULL,
    Payment_ID   INT  NOT NULL,
    Receipt_Date DATE NOT NULL,
    CONSTRAINT pk_receipt PRIMARY KEY (Receipt_ID),
    CONSTRAINT uq_receipt_payment UNIQUE (Payment_ID),
    CONSTRAINT fk_receipt_payment FOREIGN KEY (Payment_ID)
        REFERENCES PAYMENT (Payment_ID) ON DELETE CASCADE
);

-- =============================================================
-- TASK 1 : SAMPLE DATA
-- =============================================================

INSERT INTO HOSTEL (Hostel_ID, Hostel_Name, Location, Capacity) VALUES
(1, 'Sunrise Hostel',    'North Campus', 120),
(2, 'Blue Ridge Hostel', 'South Campus',  90),
(3, 'Lake View Hostel',  'East Campus',   60);

INSERT INTO STAFF (Staff_ID, Staff_Name, Designation, Salary, Hostel_ID, Supervisor_ID) VALUES
(1, 'Ramesh Iyer',   'Warden',      45000, 1, NULL),
(2, 'Sunil Kumar',   'Security',    22000, 1, 1),
(3, 'Geeta Rao',     'Cleaner',     18000, 1, 1),
(4, 'Anita Sharma',  'Warden',      46000, 2, NULL),
(5, 'Mohan Das',     'Security',    21000, 2, 4),
(6, 'Priya Menon',   'Maintenance', 25000, 2, 4),
(7, 'Kiran Bose',    'Warden',      44000, 3, NULL),
(8, 'Farhan Sheikh', 'Cleaner',     17500, 3, 7);

INSERT INTO ROOM (Hostel_ID, Room_Number, Floor) VALUES
(1, 101, 1),
(1, 102, 1),
(1, 201, 2),
(2, 101, 1),
(2, 102, 1),
(3, 101, 1);

INSERT INTO BED (Hostel_ID, Room_Number, Bed_Number, Status) VALUES
(1, 101, 1, 'Occupied'),
(1, 101, 2, 'Occupied'),
(1, 102, 1, 'Occupied'),
(1, 102, 2, 'Vacant'),
(1, 201, 1, 'Occupied'),
(1, 201, 2, 'Vacant'),
(2, 101, 1, 'Occupied'),
(2, 101, 2, 'Vacant'),
(2, 102, 1, 'Occupied'),
(2, 102, 2, 'Occupied'),
(3, 101, 1, 'Occupied'),
(3, 101, 2, 'Vacant');

INSERT INTO STUDENT (Student_ID, First_Name, Middle_Name, Last_Name, Gender, DOB, Email) VALUES
(1, 'Aditya', NULL, 'Verma',    'M', '2005-03-14', 'aditya.verma@pes.edu'),
(2, 'Neha',   'R',  'Kulkarni', 'F', '2005-07-22', 'neha.kulkarni@pes.edu'),
(3, 'Rohan',  NULL, 'Shetty',   'M', '2004-11-05', 'rohan.shetty@pes.edu'),
(4, 'Sanya',  'K',  'Malhotra', 'F', '2005-01-30', 'sanya.malhotra@pes.edu'),
(5, 'Vikram', NULL, 'Nair',     'M', '2004-09-18', 'vikram.nair@pes.edu'),
(6, 'Ishita', 'P',  'Bansal',   'F', '2005-05-09', 'ishita.bansal@pes.edu'),
(7, 'Arjun',  NULL, 'Reddy',    'M', '2005-02-27', 'arjun.reddy@pes.edu'),
(8, 'Meera',  'S',  'Pillai',   'F', '2004-12-12', 'meera.pillai@pes.edu');

INSERT INTO STUDENT_PHONE (Student_ID, Phone_Number) VALUES
(1, '9876500001'),
(1, '9876500011'),
(2, '9876500002'),
(3, '9876500003'),
(4, '9876500004'),
(4, '9876500014'),
(5, '9876500005'),
(6, '9876500006'),
(7, '9876500007'),
(8, '9876500008');

INSERT INTO FACILITY (Facility_ID, Facility_Name, Operating_Hours, Hostel_ID) VALUES
(1, 'WiFi Lounge',  '24 Hours',    1),
(2, 'Laundry Room', '06:00-20:00', 1),
(3, 'Gym',          '05:00-22:00', 2),
(4, 'Study Room',   '24 Hours',    2),
(5, 'Common Room',  '08:00-23:00', 3);

INSERT INTO USES (Student_ID, Facility_ID, Usage_Date) VALUES
(1, 1, '2026-01-20'),
(2, 1, '2026-01-20'),
(3, 1, '2026-01-22'),
(1, 2, '2026-01-21'),
(4, 3, '2026-01-20'),
(5, 3, '2026-01-21'),
(4, 4, '2026-01-25'),
(6, 4, '2026-01-22'),
(7, 5, '2026-01-23');

INSERT INTO ALLOCATION
(Allocation_ID, Student_ID, Hostel_ID, Room_Number, Allocation_Date, Check_in_Date, Check_out_Date) VALUES
(1, 1, 1, 101, '2026-01-05', '2026-01-06', NULL),
(2, 2, 1, 101, '2026-01-05', '2026-01-06', NULL),
(3, 3, 1, 102, '2026-01-06', '2026-01-07', NULL),
(4, 4, 2, 101, '2026-01-05', '2026-01-06', NULL),
(5, 5, 2, 102, '2026-01-06', '2026-01-07', NULL),
(6, 6, 2, 102, '2026-01-06', '2026-01-07', NULL),
(7, 7, 3, 101, '2026-01-07', '2026-01-08', NULL),
(8, 3, 1, 201, '2025-06-01', '2025-06-02', '2025-12-20');

INSERT INTO PAYMENT (Payment_ID, Student_ID, Payment_Date, Amount, Payment_Type) VALUES
(1, 1, '2026-01-10', 45000, 'Online'),
(2, 2, '2026-01-11', 45000, 'Cash'),
(3, 3, '2026-01-12', 42000, 'Card'),
(4, 4, '2026-01-10', 48000, 'Online'),
(5, 5, '2026-01-13', 48000, 'Cheque'),
(6, 6, '2026-01-14', 48000, 'Online'),
(7, 7, '2026-01-15', 40000, 'Cash'),
(8, 1, '2026-06-01', 45000, 'Online');

INSERT INTO RECEIPT (Receipt_ID, Payment_ID, Receipt_Date) VALUES
(1, 1, '2026-01-10'),
(2, 2, '2026-01-11'),
(3, 3, '2026-01-12'),
(4, 4, '2026-01-10'),
(5, 5, '2026-01-13'),
(6, 6, '2026-01-14'),
(7, 7, '2026-01-15');

-- Verify tables/data
-- SELECT * FROM HOSTEL; SELECT * FROM STAFF; ... etc.
SELECT * FROM HOSTEL;

SELECT * FROM STAFF;

SELECT * FROM ROOM;

SELECT * FROM BED;

SELECT * FROM STUDENT;

SELECT * FROM STUDENT_PHONE;

SELECT * FROM FACILITY;

SELECT * FROM USES;

SELECT * FROM ALLOCATION;

SELECT * FROM PAYMENT;

SELECT * FROM RECEIPT;



-- =============================================================
-- TASK 2 : PART A - DML AND SET OPERATIONS (Q1 - Q10)
-- =============================================================

-- Q1. Insert a new student, Kabir S. Oberoi.
INSERT INTO STUDENT (Student_ID, First_Name, Middle_Name, Last_Name, Gender, DOB, Email)
VALUES (9, 'Kabir', 'S', 'Oberoi', 'M', '2005-08-19', 'kabir.oberoi@pes.edu');

-- Q2. Add both of Kabir's phone numbers in a single INSERT.
INSERT INTO STUDENT_PHONE (Student_ID, Phone_Number) VALUES
(9, '9876500009'),
(9, '9876500019');

-- Q3. Record three facility usage events in a single INSERT.
INSERT INTO USES (Student_ID, Facility_ID, Usage_Date) VALUES
(9, 1, '2026-08-22'),
(9, 5, '2026-08-23'),
(5, 3, '2026-08-22');

-- Q4. 10% salary hike for every Warden across all hostels.
UPDATE STAFF
SET Salary = Salary * 1.10
WHERE Designation = 'Warden';

-- Q5. Rohan (Student 3) checks out of Room 102, Hostel 1 on 2026-08-20;
--     close his current allocation and free his bed (Bed 1 in that room).
UPDATE ALLOCATION
SET Check_out_Date = '2026-08-20'
WHERE Student_ID = 3 AND Hostel_ID = 1 AND Room_Number = 102
  AND Check_out_Date IS NULL;

UPDATE BED
SET Status = 'Vacant'
WHERE Hostel_ID = 1 AND Room_Number = 102 AND Bed_Number = 1;

-- Q6. Record Kabir's new payment (45000, Online, 2026-08-22) and its receipt.
INSERT INTO PAYMENT (Payment_ID, Student_ID, Payment_Date, Amount, Payment_Type)
VALUES (9, 9, '2026-08-22', 45000, 'Online');

INSERT INTO RECEIPT (Receipt_ID, Payment_ID, Receipt_Date)
VALUES (8, 9, '2026-08-22');

-- Q7. Delete every payment that has no matching receipt (subquery, no hard-coded IDs).
DELETE FROM PAYMENT
WHERE Payment_ID NOT IN (SELECT Payment_ID FROM RECEIPT);

-- Q8. Staff working in Hostel 1 + students currently allocated to Hostel 1 (UNION ALL).
SELECT Staff_Name AS Name, 'Staff' AS Role
FROM STAFF
WHERE Hostel_ID = 1
UNION ALL
SELECT CONCAT(s.First_Name, ' ', s.Last_Name) AS Name, 'Student' AS Role
FROM STUDENT s
JOIN ALLOCATION a ON s.Student_ID = a.Student_ID
WHERE a.Hostel_ID = 1 AND a.Check_out_Date IS NULL;

-- Q9. Students who have BOTH made a payment AND used a facility (INTERSECT).
SELECT Student_ID FROM PAYMENT
INTERSECT
SELECT Student_ID FROM USES;

-- Q10. Students who have never made a payment (EXCEPT).
SELECT Student_ID FROM STUDENT
EXCEPT
SELECT Student_ID FROM PAYMENT;

-- =============================================================
-- TASK 3 : PART B - JOIN QUERIES (Q1 - Q12)
-- =============================================================

-- Q1. Students with an active allocation (Check_out_Date IS NULL).
SELECT s.Student_ID, s.First_Name, s.Middle_Name, s.Last_Name, h.Hostel_Name, a.Room_Number
FROM STUDENT s
JOIN ALLOCATION a ON s.Student_ID = a.Student_ID
JOIN HOSTEL h    ON a.Hostel_ID  = h.Hostel_ID
WHERE a.Check_out_Date IS NULL;

-- Q2. Every staff member with their supervisor's name (self LEFT JOIN).
SELECT e.Staff_ID, e.Staff_Name, sup.Staff_Name AS Supervisor_Name
FROM STAFF e
LEFT JOIN STAFF sup ON e.Supervisor_ID = sup.Staff_ID;

-- Q3. Every payment with paying student's name and receipt number (if any).
SELECT p.Payment_ID,
CONCAT(s.First_Name, ' ', s.Last_Name) AS Student_Name, p.Amount, r.Receipt_ID
FROM PAYMENT p
JOIN STUDENT s ON p.Student_ID = s.Student_ID
LEFT JOIN RECEIPT r ON p.Payment_ID = r.Payment_ID;

-- Q4. Every student who has never used any facility.
SELECT s.Student_ID, s.First_Name, s.Last_Name
FROM STUDENT s
LEFT JOIN USES u ON s.Student_ID = u.Student_ID
WHERE u.Student_ID IS NULL;

-- Q5. Current resident count per hostel (include hostels with zero).
SELECT h.Hostel_ID, h.Hostel_Name, COUNT(a.Student_ID) AS Current_Residents
FROM HOSTEL h
LEFT JOIN ALLOCATION a
ON h.Hostel_ID = a.Hostel_ID AND a.Check_out_Date IS NULL
GROUP BY h.Hostel_ID, h.Hostel_Name;

-- Q6. Facility usage records: facility name, student name, usage date.
SELECT f.Facility_Name,
CONCAT(s.First_Name, ' ', s.Last_Name) AS Student_Name,
u.Usage_Date
FROM USES u
JOIN FACILITY f ON u.Facility_ID = f.Facility_ID
JOIN STUDENT s  ON u.Student_ID  = s.Student_ID
ORDER BY f.Facility_Name, u.Usage_Date;

-- Q7. Vacant bed count per room.
SELECT r.Hostel_ID, r.Room_Number,
SUM(CASE WHEN b.Status = 'Vacant' THEN 1 ELSE 0 END) AS Vacant_Beds
FROM ROOM r
LEFT JOIN BED b
ON r.Hostel_ID = b.Hostel_ID AND r.Room_Number = b.Room_Number
GROUP BY r.Hostel_ID, r.Room_Number;

-- Q8. Every staff member with the name and location of their hostel.
SELECT st.Staff_Name, h.Hostel_Name, h.Location
FROM STAFF st
JOIN HOSTEL h ON st.Hostel_ID = h.Hostel_ID;

-- Q9. Total fee revenue per hostel from currently-residing students.
SELECT h.Hostel_ID, h.Hostel_Name, COALESCE(SUM(p.Amount), 0) AS Total_Revenue
FROM HOSTEL h
JOIN ALLOCATION a
ON h.Hostel_ID = a.Hostel_ID AND a.Check_out_Date IS NULL
LEFT JOIN PAYMENT p ON a.Student_ID = p.Student_ID
GROUP BY h.Hostel_ID, h.Hostel_Name;

-- Q10. Every facility with usage count (include never-used facilities).
SELECT f.Facility_ID, f.Facility_Name, COUNT(u.Student_ID) AS Times_Used
FROM FACILITY f
LEFT JOIN USES u ON f.Facility_ID = u.Facility_ID
GROUP BY f.Facility_ID, f.Facility_Name;

-- Q11. RIGHT JOIN: all facilities with the hostel providing each.
SELECT h.Hostel_Name, f.Facility_Name
FROM HOSTEL h
RIGHT JOIN FACILITY f ON h.Hostel_ID = f.Hostel_ID;

-- Q12. LEFT JOIN: all students with their assigned room (NULL if none, e.g. Rohan).
SELECT s.First_Name, s.Last_Name, s.Email, a.Room_Number
FROM STUDENT s
LEFT JOIN ALLOCATION a
ON s.Student_ID = a.Student_ID AND a.Check_out_Date IS NULL;

-- =============================================================
-- END OF FILE
-- =============================================================
