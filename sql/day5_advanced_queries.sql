-- ============================================================================
-- Day 5: Advanced SQL Queries (CASE WHEN & JOINs)
-- Database: poultry_qa_day4.db (tables: quality_logs, farms)
-- ============================================================================

-- 1. CAPA Closure Rate % & Status Breakdown by Farm (CASE WHEN + Conditional Aggregation)
SELECT
    Farm_Name,
    COUNT(*) AS Total_Inspections,
    SUM(CASE WHEN CAPA_Status <> 'N/A' THEN 1 ELSE 0 END) AS Total_Issues,
    SUM(CASE WHEN CAPA_Status = 'Closed' THEN 1 ELSE 0 END) AS Closed_CAPAs,
    SUM(CASE WHEN CAPA_Status = 'Overdue' THEN 1 ELSE 0 END) AS Overdue_CAPAs,
    ROUND(
        100.0 * SUM(CASE WHEN CAPA_Status = 'Closed' THEN 1 ELSE 0 END)
        / NULLIF(SUM(CASE WHEN CAPA_Status <> 'N/A' THEN 1 ELSE 0 END), 0),
        1
    ) AS Closure_Rate_Pct
FROM quality_logs
GROUP BY Farm_Name
ORDER BY Closure_Rate_Pct DESC;

-- 2. INNER JOIN quality_logs with farms dimension table (Region, Capacity & Water Excess per 10k Birds)
SELECT
    f.Farm_Name,
    f.Region,
    f.Capacity_Birds,
    f.Supervisor,
    COUNT(q.Record_ID) AS Total_Inspections,
    SUM(CASE WHEN q.Water_Variance_L > 0 THEN q.Water_Variance_L ELSE 0 END) AS Total_Water_Excess_L,
    ROUND(
        SUM(CASE WHEN q.Water_Variance_L > 0 THEN q.Water_Variance_L ELSE 0 END) * 1.0 / (f.Capacity_Birds / 10000.0),
        1
    ) AS Excess_L_Per_10k_Birds
FROM quality_logs q
INNER JOIN farms f ON q.Farm_Name = f.Farm_Name
GROUP BY f.Farm_Name, f.Region, f.Capacity_Birds, f.Supervisor
ORDER BY Excess_L_Per_10k_Birds DESC;

-- 3. Severity Risk Matrix by Farm (Pivot-style SQL using CASE WHEN)
SELECT
    Farm_Name,
    SUM(CASE WHEN Severity = 'High' THEN 1 ELSE 0 END) AS High_Risk,
    SUM(CASE WHEN Severity = 'Medium' THEN 1 ELSE 0 END) AS Medium_Risk,
    SUM(CASE WHEN Severity = 'Low' THEN 1 ELSE 0 END) AS Low_Risk,
    SUM(CASE WHEN Severity = 'High' AND CAPA_Status = 'Overdue' THEN 1 ELSE 0 END) AS High_Risk_Overdue
FROM quality_logs
WHERE Issue_Category <> 'No Issue'
GROUP BY Farm_Name
ORDER BY High_Risk DESC, High_Risk_Overdue DESC;

-- 4. Water Excess Attribution: Water Leakage vs All Other Records (JOIN + CASE WHEN)
SELECT
    CASE
        WHEN q.Issue_Category = 'Water Leakage' THEN 'Water Leakage'
        ELSE 'Other Categories'
    END AS Category_Group,
    COUNT(*) AS Records_Count,
    ROUND(AVG(q.Water_Variance_L), 1) AS Avg_Variance_L,
    SUM(CASE WHEN q.Water_Variance_L > 0 THEN q.Water_Variance_L ELSE 0 END) AS Total_Excess_L
FROM quality_logs q
GROUP BY Category_Group
ORDER BY Avg_Variance_L DESC;
