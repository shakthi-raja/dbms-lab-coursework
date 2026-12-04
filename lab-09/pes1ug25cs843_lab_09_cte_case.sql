-- =====================================================================
-- PES University - Department of Computer Science & Engineering
-- UE24CS351A - Database Management Systems
-- Lab 09 | Advanced SQL (CTE and CASE)
-- Smart Hostel Management System (HOSTEL_LAB9)
-- SRN: PES1UG25CS843
-- Name: Shakthi Raja G P
-- =====================================================================

USE HOSTEL_LAB9;

-- =====================================================================
-- Q1. Resident payment leaders
-- Compare every hostel's average resident payment total. Keep hostels 
-- beating the campus benchmark average. Name each such hostel's largest 
-- resident payers.
-- =====================================================================
WITH resident_totals AS (
    SELECT 
        a.Hostel_ID,
        h.Hostel_Name,
        s.Student_ID,
        CONCAT(s.First_Name, ' ', s.Last_Name) AS Student_Name,
        COALESCE(SUM(p.Amount), 0) AS Total_Paid
    FROM ALLOCATE a
    JOIN HOSTEL h ON a.Hostel_ID = h.Hostel_ID
    JOIN STUDENT s ON a.Student_ID = s.Student_ID
    LEFT JOIN PAYMENT p ON s.Student_ID = p.Student_ID
    GROUP BY a.Hostel_ID, h.Hostel_Name, s.Student_ID, s.First_Name, s.Last_Name
),
hostel_averages AS (
    SELECT 
        Hostel_ID,
        Hostel_Name,
        AVG(Total_Paid) AS Avg_Hostel_Paid,
        MAX(Total_Paid) AS Max_Hostel_Paid
    FROM resident_totals
    GROUP BY Hostel_ID, Hostel_Name
),
campus_benchmark AS (
    SELECT AVG(Total_Paid) AS Campus_Avg FROM resident_totals
)
SELECT 
    ha.Hostel_ID,
    ha.Hostel_Name,
    ROUND(ha.Avg_Hostel_Paid, 2) AS Hostel_Avg_Payment,
    ROUND(cb.Campus_Avg, 2) AS Campus_Benchmark,
    rt.Student_ID AS Top_Payer_ID,
    rt.Student_Name AS Top_Payer_Name,
    rt.Total_Paid AS Top_Payer_Amount
FROM hostel_averages ha
CROSS JOIN campus_benchmark cb
JOIN resident_totals rt ON ha.Hostel_ID = rt.Hostel_ID AND rt.Total_Paid = ha.Max_Hostel_Paid
WHERE ha.Avg_Hostel_Paid > cb.Campus_Avg
ORDER BY ha.Hostel_ID, rt.Student_ID;


-- =====================================================================
-- Q2. Superior salary inversions
-- Some staff earn more than their superiors. Superiors include supervisors 
-- at every level above. Summarise each affected staff member's salary inversions.
-- =====================================================================
WITH RECURSIVE superiors AS (
    -- Anchor member: direct supervisors
    SELECT 
        s.Staff_ID,
        s.Name AS Staff_Name,
        s.Salary AS Staff_Salary,
        s.Supervisor_ID,
        1 AS Hierarchy_Level
    FROM STAFF s
    WHERE s.Supervisor_ID IS NOT NULL

    UNION ALL

    -- Recursive member: superiors of supervisors
    SELECT 
        sup.Staff_ID,
        sup.Staff_Name,
        sup.Staff_Salary,
        s.Supervisor_ID,
        sup.Hierarchy_Level + 1
    FROM superiors sup
    JOIN STAFF s ON sup.Supervisor_ID = s.Staff_ID
    WHERE s.Supervisor_ID IS NOT NULL
)
SELECT 
    sup.Staff_ID,
    sup.Staff_Name,
    sup.Staff_Salary,
    COUNT(sup.Supervisor_ID) AS Inversion_Count,
    GROUP_CONCAT(CONCAT(s.Name, ' (₹', s.Salary, ', L', sup.Hierarchy_Level, ')') ORDER BY sup.Hierarchy_Level SEPARATOR '; ') AS Superiors_Outearned
FROM superiors sup
JOIN STAFF s ON sup.Supervisor_ID = s.Staff_ID
WHERE sup.Staff_Salary > s.Salary
GROUP BY sup.Staff_ID, sup.Staff_Name, sup.Staff_Salary
ORDER BY Inversion_Count DESC, sup.Staff_Salary DESC;


-- =====================================================================
-- Q3. Room occupancy reconciliation
-- Reconcile every room's bed flags against residents. Each room receives 
-- exactly one reconciliation status. Report each hostel's status tallies 
-- and corrections.
-- =====================================================================
WITH room_beds AS (
    SELECT 
        r.Hostel_ID,
        r.Room_Number,
        COUNT(b.Bed_Number) AS Total_Beds,
        SUM(CASE WHEN b.Availability = 'N' THEN 1 ELSE 0 END) AS Beds_Marked_Occupied,
        SUM(CASE WHEN b.Availability = 'Y' THEN 1 ELSE 0 END) AS Beds_Marked_Available
    FROM ROOM r
    LEFT JOIN BED b ON r.Hostel_ID = b.Hostel_ID AND r.Room_Number = b.Room_Number
    GROUP BY r.Hostel_ID, r.Room_Number
),
room_residents AS (
    SELECT 
        Hostel_ID,
        Room_Number,
        COUNT(*) AS Active_Residents
    FROM ALLOCATE
    WHERE Check_in_Date IS NOT NULL AND Check_out_Date IS NULL
    GROUP BY Hostel_ID, Room_Number
),
reconciliation AS (
    SELECT 
        rb.Hostel_ID,
        rb.Room_Number,
        rb.Total_Beds,
        COALESCE(rb.Beds_Marked_Occupied, 0) AS Beds_Occupied,
        COALESCE(rr.Active_Residents, 0) AS Actual_Residents,
        CASE 
            WHEN rb.Total_Beds = 0 AND COALESCE(rr.Active_Residents, 0) > 0 THEN 'Error: Residents in Bedless Room'
            WHEN rb.Total_Beds = 0 THEN 'Vacant Bedless Room'
            WHEN COALESCE(rb.Beds_Marked_Occupied, 0) = COALESCE(rr.Active_Residents, 0) THEN 'Reconciled'
            WHEN COALESCE(rb.Beds_Marked_Occupied, 0) < COALESCE(rr.Active_Residents, 0) THEN 'Discrepancy: Under-reported Occupancy'
            ELSE 'Discrepancy: Ghost Occupancy'
        END AS Recon_Status
    FROM room_beds rb
    LEFT JOIN room_residents rr ON rb.Hostel_ID = rr.Hostel_ID AND rb.Room_Number = rr.Room_Number
)
SELECT 
    Hostel_ID,
    COUNT(*) AS Total_Rooms,
    SUM(CASE WHEN Recon_Status = 'Reconciled' THEN 1 ELSE 0 END) AS Reconciled_Rooms,
    SUM(CASE WHEN Recon_Status LIKE 'Discrepancy%' OR Recon_Status LIKE 'Error%' THEN 1 ELSE 0 END) AS Discrepancy_Rooms,
    GROUP_CONCAT(DISTINCT CASE WHEN Recon_Status != 'Reconciled' THEN CONCAT(Room_Number, ' (', Recon_Status, ')') END SEPARATOR '; ') AS Discrepant_Rooms_Details
FROM reconciliation
GROUP BY Hostel_ID
ORDER BY Hostel_ID;


-- =====================================================================
-- Q4. Staff salary revision
-- Apply the published salary revision to everyone. Enforce every supervisor 
-- cap exactly as defined. Compare each hostel's current and revised payroll.
-- =====================================================================
WITH RECURSIVE revised_salaries AS (
    SELECT 
        s.Staff_ID,
        s.Name,
        s.Job,
        s.Hostel_ID,
        s.Salary AS Current_Salary,
        CASE 
            WHEN s.Supervisor_ID IS NULL THEN ROUND(s.Salary * 1.10, 2)
            WHEN ROUND(s.Salary * 1.10, 2) > sup.Salary THEN sup.Salary
            ELSE ROUND(s.Salary * 1.10, 2)
        END AS Revised_Salary
    FROM STAFF s
    LEFT JOIN STAFF sup ON s.Supervisor_ID = sup.Staff_ID
)
SELECT 
    h.Hostel_ID,
    h.Hostel_Name,
    COUNT(r.Staff_ID) AS Total_Staff,
    SUM(r.Current_Salary) AS Current_Payroll,
    SUM(r.Revised_Salary) AS Revised_Payroll,
    ROUND(SUM(r.Revised_Salary) - SUM(r.Current_Salary), 2) AS Payroll_Increase
FROM HOSTEL h
JOIN revised_salaries r ON h.Hostel_ID = r.Hostel_ID
GROUP BY h.Hostel_ID, h.Hostel_Name
ORDER BY h.Hostel_ID;


-- =====================================================================
-- Q5. Facility engagement profile
-- Profile each current resident's home facility engagement. Every resident 
-- belongs to one engagement class. Report each hostel's most common 
-- engagement classes.
-- =====================================================================
WITH resident_home_facilities AS (
    SELECT 
        a.Hostel_ID,
        h.Hostel_Name,
        a.Student_ID,
        COUNT(DISTINCT u.Facility_ID) AS Facilities_Used,
        CASE 
            WHEN COUNT(DISTINCT u.Facility_ID) >= 3 THEN 'High'
            WHEN COUNT(DISTINCT u.Facility_ID) = 2 THEN 'Moderate'
            WHEN COUNT(DISTINCT u.Facility_ID) = 1 THEN 'Low'
            ELSE 'Zero'
        END AS Engagement_Class
    FROM ALLOCATE a
    JOIN HOSTEL h ON a.Hostel_ID = h.Hostel_ID
    LEFT JOIN (
        SELECT u.Student_ID, u.Facility_ID, f.Hostel_ID
        FROM USES u
        JOIN FACILITY f ON u.Facility_ID = f.Facility_ID
    ) u ON a.Student_ID = u.Student_ID AND a.Hostel_ID = u.Hostel_ID
    WHERE a.Check_in_Date IS NOT NULL AND a.Check_out_Date IS NULL
    GROUP BY a.Hostel_ID, h.Hostel_Name, a.Student_ID
),
class_counts AS (
    SELECT 
        Hostel_ID,
        Hostel_Name,
        Engagement_Class,
        COUNT(*) AS Resident_Count
    FROM resident_home_facilities
    GROUP BY Hostel_ID, Hostel_Name, Engagement_Class
),
max_counts AS (
    SELECT 
        Hostel_ID,
        MAX(Resident_Count) AS Max_Count
    FROM class_counts
    GROUP BY Hostel_ID
)
SELECT 
    cc.Hostel_ID,
    cc.Hostel_Name,
    cc.Engagement_Class AS Dominant_Engagement_Class,
    cc.Resident_Count AS Residents_In_Class,
    (SELECT COUNT(*) FROM resident_home_facilities rhf WHERE rhf.Hostel_ID = cc.Hostel_ID) AS Total_Active_Residents
FROM class_counts cc
JOIN max_counts mc ON cc.Hostel_ID = mc.Hostel_ID AND cc.Resident_Count = mc.Max_Count
ORDER BY cc.Hostel_ID, cc.Engagement_Class;


-- =====================================================================
-- Q6. Daily fee ledger
-- Simulate every resident's daily hostel fee ledger. Late fees compound 
-- under the published rules. Report each penalised student's fees and balance.
-- =====================================================================
WITH RECURSIVE calendar AS (
    SELECT CAST('2025-08-01' AS DATE) AS ledger_date
    UNION ALL
    SELECT ledger_date + INTERVAL 1 DAY
    FROM calendar
    WHERE ledger_date < '2025-08-15'
),
student_daily_ledger AS (
    SELECT 
        c.ledger_date,
        s.Student_ID,
        CONCAT(s.First_Name, ' ', s.Last_Name) AS Student_Name,
        a.Hostel_ID,
        1000.00 AS Base_Fee,
        CASE 
            WHEN c.ledger_date <= '2025-08-05' THEN 0.00
            ELSE ROUND(100.00 * POW(1.05, DATEDIFF(c.ledger_date, '2025-08-05')), 2)
        END AS Compounded_Late_Fee,
        COALESCE((
            SELECT SUM(p.Amount) 
            FROM PAYMENT p 
            WHERE p.Student_ID = s.Student_ID AND p.Payment_Date <= c.ledger_date
        ), 0.00) AS Cumulative_Paid
    FROM calendar c
    JOIN ALLOCATE a ON (a.Check_in_Date <= c.ledger_date AND (a.Check_out_Date IS NULL OR a.Check_out_Date >= c.ledger_date))
    JOIN STUDENT s ON a.Student_ID = s.Student_ID
),
penalised_summary AS (
    SELECT 
        Student_ID,
        Student_Name,
        Hostel_ID,
        SUM(Base_Fee) AS Total_Base_Fee,
        SUM(Compounded_Late_Fee) AS Total_Late_Penalty,
        MAX(Cumulative_Paid) AS Total_Paid_To_Date,
        ROUND((SUM(Base_Fee) + SUM(Compounded_Late_Fee)) - MAX(Cumulative_Paid), 2) AS Outstanding_Balance
    FROM student_daily_ledger
    WHERE ledger_date > '2025-08-05'
    GROUP BY Student_ID, Student_Name, Hostel_ID
)
SELECT 
    Student_ID,
    Student_Name,
    Hostel_ID,
    Total_Base_Fee,
    Total_Late_Penalty,
    Total_Paid_To_Date,
    Outstanding_Balance
FROM penalised_summary
WHERE Outstanding_Balance > 0
ORDER BY Outstanding_Balance DESC
LIMIT 10;
