-- ============================================================
-- DBMS Lab 06 | Nested and Correlated Queries
-- Smart Hostel Management System
-- Name: Adishree Gupta
-- SRN : <YOUR_SRN_HERE>
-- ============================================================

USE smart_hostel;

-- Set prompt so SRN + active DB show on every line (run in the MySQL client):
-- prompt (\U) [\d] > 

-- ============================================================
-- TASK 1: NESTED (NON-CORRELATED) QUERIES
-- ============================================================

-- Task 1.1  Hostels whose capacity is greater than the average capacity of all hostels
SELECT Hostel_ID, Hostel_Name, Capacity
FROM HOSTEL
WHERE Capacity > (SELECT AVG(Capacity) FROM HOSTEL);

-- Task 1.2  Students who made a payment equal to the highest payment amount
SELECT Student_ID, First_Name, Last_Name
FROM STUDENT
WHERE Student_ID IN (
    SELECT Student_ID FROM PAYMENT
    WHERE Amount = (SELECT MAX(Amount) FROM PAYMENT)
);

-- Task 1.3  Students with at least one payment greater than the average of all payments
SELECT Student_ID, First_Name, Last_Name
FROM STUDENT
WHERE Student_ID IN (
    SELECT Student_ID FROM PAYMENT
    WHERE Amount > (SELECT AVG(Amount) FROM PAYMENT)
);

-- Task 1.4  Staff whose salary is greater than the average salary of all staff
SELECT Staff_ID, Name, Designation, Salary
FROM STAFF
WHERE Salary > (SELECT AVG(Salary) FROM STAFF);

-- Task 1.5  Students allocated to the hostel with the maximum capacity (IN operator)
SELECT Student_ID, First_Name, Last_Name
FROM STUDENT
WHERE Student_ID IN (
    SELECT Student_ID FROM ALLOCATE
    WHERE Hostel_ID IN (
        SELECT Hostel_ID FROM HOSTEL
        WHERE Capacity = (SELECT MAX(Capacity) FROM HOSTEL)
    )
);

-- Task 1.6  Students who have never made a payment (NOT IN operator)
SELECT Student_ID, First_Name, Last_Name
FROM STUDENT
WHERE Student_ID NOT IN (
    SELECT Student_ID FROM PAYMENT
);

-- Task 1.7  Staff whose salary is greater than every staff member in hostel H003 (ALL)
SELECT Staff_ID, Name, Salary, Hostel_ID
FROM STAFF
WHERE Salary > ALL (
    SELECT Salary FROM STAFF WHERE Hostel_ID = 'H003'
);

-- Task 1.8  Staff whose salary is greater than at least one staff member in hostel H004 (ANY)
SELECT Staff_ID, Name, Salary, Hostel_ID
FROM STAFF
WHERE Salary > ANY (
    SELECT Salary FROM STAFF WHERE Hostel_ID = 'H004'
);

-- Task 1.9  Students who made a payment equal to the minimum payment amount
SELECT Student_ID, First_Name, Last_Name
FROM STUDENT
WHERE Student_ID IN (
    SELECT Student_ID FROM PAYMENT
    WHERE Amount = (SELECT MIN(Amount) FROM PAYMENT)
);

-- Task 1.10 Paying students whose total payment exceeds the average of the per-student totals
SELECT S.Student_ID, S.First_Name, S.Last_Name, SUM(P.Amount) AS Total_Paid
FROM STUDENT S
JOIN PAYMENT P ON S.Student_ID = P.Student_ID
GROUP BY S.Student_ID, S.First_Name, S.Last_Name
HAVING SUM(P.Amount) > (
    SELECT AVG(Student_Total)
    FROM (
        SELECT SUM(Amount) AS Student_Total
        FROM PAYMENT
        GROUP BY Student_ID
    ) AS Totals
);

-- Task 1.11 Students who made a payment greater than the average payment of students in hostel H002
SELECT Student_ID, First_Name, Last_Name
FROM STUDENT
WHERE Student_ID IN (
    SELECT Student_ID FROM PAYMENT
    WHERE Amount > (
        SELECT AVG(Amount) FROM PAYMENT
        WHERE Student_ID IN (
            SELECT Student_ID FROM ALLOCATE WHERE Hostel_ID = 'H002'
        )
    )
);

-- ============================================================
-- TASK 2: CORRELATED QUERIES
-- ============================================================

-- Task 2.1  Staff whose salary is greater than the average salary of staff in the SAME hostel
SELECT S1.Staff_ID, S1.Name, S1.Salary, S1.Hostel_ID
FROM STAFF S1
WHERE S1.Salary > (
    SELECT AVG(S2.Salary) FROM STAFF S2
    WHERE S2.Hostel_ID = S1.Hostel_ID
);

-- Task 2.2  Students with at least one payment greater than their OWN average payment
SELECT S.Student_ID, S.First_Name, S.Last_Name
FROM STUDENT S
WHERE EXISTS (
    SELECT 1 FROM PAYMENT P
    WHERE P.Student_ID = S.Student_ID
      AND P.Amount > (
          SELECT AVG(P2.Amount) FROM PAYMENT P2
          WHERE P2.Student_ID = S.Student_ID
      )
);

-- Task 2.3  Students with at least one payment of more than 30000 (EXISTS)
SELECT S.Student_ID, S.First_Name, S.Last_Name
FROM STUDENT S
WHERE EXISTS (
    SELECT 1 FROM PAYMENT P
    WHERE P.Student_ID = S.Student_ID AND P.Amount > 30000
);

-- Task 2.4  Students who have never made any payment (NOT EXISTS) -- compare with 1.6
SELECT S.Student_ID, S.First_Name, S.Last_Name
FROM STUDENT S
WHERE NOT EXISTS (
    SELECT 1 FROM PAYMENT P WHERE P.Student_ID = S.Student_ID
);

-- Task 2.5  Students who use at least one facility (EXISTS)
SELECT S.Student_ID, S.First_Name, S.Last_Name
FROM STUDENT S
WHERE EXISTS (
    SELECT 1 FROM USES U WHERE U.Student_ID = S.Student_ID
);

-- Task 2.6  Staff who earn the highest salary in the hostel where they work
SELECT S1.Staff_ID, S1.Name, S1.Salary, S1.Hostel_ID
FROM STAFF S1
WHERE S1.Salary = (
    SELECT MAX(S2.Salary) FROM STAFF S2
    WHERE S2.Hostel_ID = S1.Hostel_ID
);

-- Task 2.7  Allocations belonging to a room with more than one student (correlated COUNT)
SELECT A1.Hostel_ID, A1.Room_Number, A1.Student_ID
FROM ALLOCATE A1
WHERE (
    SELECT COUNT(*) FROM ALLOCATE A2
    WHERE A2.Hostel_ID = A1.Hostel_ID
      AND A2.Room_Number = A1.Room_Number
) > 1;

-- Task 2.8  Students whose number of payments exceeds the average payments per paying student
SELECT S.Student_ID, S.First_Name, S.Last_Name,
       (SELECT COUNT(*) FROM PAYMENT P WHERE P.Student_ID = S.Student_ID) AS Num_Payments
FROM STUDENT S
WHERE (SELECT COUNT(*) FROM PAYMENT P WHERE P.Student_ID = S.Student_ID) > (
    SELECT AVG(Cnt) FROM (
        SELECT COUNT(*) AS Cnt FROM PAYMENT GROUP BY Student_ID
    ) AS PerStudent
);

-- Task 2.9  Staff whose salary is not shared by any other staff (correlated COUNT), salary DESC
SELECT S1.Staff_ID, S1.Name, S1.Salary
FROM STAFF S1
WHERE (
    SELECT COUNT(*) FROM STAFF S2
    WHERE S2.Salary = S1.Salary
) = 1
ORDER BY S1.Salary DESC;

-- Task 2.10 Students who use EVERY facility that student S001 uses (double NOT EXISTS)
SELECT S.Student_ID, S.First_Name, S.Last_Name
FROM STUDENT S
WHERE NOT EXISTS (
    SELECT 1 FROM USES U1
    WHERE U1.Student_ID = 'S001'
      AND NOT EXISTS (
          SELECT 1 FROM USES U2
          WHERE U2.Student_ID = S.Student_ID
            AND U2.Facility_ID = U1.Facility_ID
      )
);

-- Task 2.11 Students for whom more than one receipt has been generated (correlated over RECEIPT + PAYMENT)
SELECT S.Student_ID, S.First_Name, S.Last_Name,
       (SELECT COUNT(*) FROM RECEIPT R
        JOIN PAYMENT P ON R.Payment_ID = P.Payment_ID
        WHERE P.Student_ID = S.Student_ID) AS Num_Receipts
FROM STUDENT S
WHERE (
    SELECT COUNT(*) FROM RECEIPT R
    JOIN PAYMENT P ON R.Payment_ID = P.Payment_ID
    WHERE P.Student_ID = S.Student_ID
) > 1;
