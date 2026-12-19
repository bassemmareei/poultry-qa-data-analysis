-- ============================================================================
-- Day 4: Basic SQL Queries (SELECT, WHERE, GROUP BY, HAVING, ORDER BY)
-- Dataset: Poultry Quality & Water Efficiency (180 cleaned records)
-- ============================================================================

-- 1. Preview first 10 records
SELECT Record_ID, Inspection_Date, Farm_Name, Audit_Type, Issue_Category, CAPA_Status, Water_Variance_L
FROM quality_logs
LIMIT 10;

-- 2. Filter critical overdue CAPAs (WHERE + ORDER BY)
SELECT Record_ID, Inspection_Date, Farm_Name, Issue_Category, Severity, Water_Variance_L
FROM quality_logs
WHERE CAPA_Status = 'Overdue'
ORDER BY Inspection_Date ASC;

-- 3. Count inspections & nonconformities per Farm (GROUP BY)
SELECT
    Farm_Name,
    COUNT(*) AS Total_Inspections,
    ROUND(AVG(Water_Variance_L), 1) AS Avg_Water_Variance_L
FROM quality_logs
GROUP BY Farm_Name
ORDER BY Avg_Water_Variance_L DESC;

-- 4. Issue Category frequency & average water impact (WHERE + GROUP BY + HAVING)
SELECT
    Issue_Category,
    COUNT(*) AS Issue_Count,
    ROUND(AVG(Water_Variance_L), 1) AS Avg_Water_Variance_L,
    SUM(CASE WHEN Water_Variance_L > 0 THEN Water_Variance_L ELSE 0 END) AS Total_Excess_L
FROM quality_logs
WHERE Issue_Category <> 'No Issue'
GROUP BY Issue_Category
HAVING COUNT(*) >= 15
ORDER BY Issue_Count DESC;

-- 5. Audit Type distribution across farms
SELECT
    Audit_Type,
    COUNT(*) AS Audits_Count,
    ROUND(AVG(Days_To_Close), 1) AS Avg_Days_To_Close
FROM quality_logs
WHERE CAPA_Status = 'Closed'
GROUP BY Audit_Type
ORDER BY Audits_Count DESC;
