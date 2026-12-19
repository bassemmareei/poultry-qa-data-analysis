-- ============================================================================
-- Day 6: SQL Window Functions (Trend Analysis & Repeat Offender Ranking)
-- Database: poultry_qa_day4.db (table: quality_logs)
-- ============================================================================

-- 1. Monthly Trend, MoM Issue Change & Cumulative Water Excess (LAG + Running SUM)
WITH Monthly_Stats AS (
    SELECT
        Month_Year,
        COUNT(*) AS Total_Inspections,
        SUM(CASE WHEN Issue_Category <> 'No Issue' THEN 1 ELSE 0 END) AS Total_Issues,
        ROUND(
            100.0 * SUM(CASE WHEN CAPA_Status = 'Closed' THEN 1 ELSE 0 END)
            / NULLIF(SUM(CASE WHEN CAPA_Status <> 'N/A' THEN 1 ELSE 0 END), 0),
            1
        ) AS Closure_Rate_Pct,
        SUM(CASE WHEN Water_Variance_L > 0 THEN Water_Variance_L ELSE 0 END) AS Monthly_Water_Excess_L
    FROM quality_logs
    GROUP BY Month_Year
)
SELECT
    Month_Year,
    Total_Inspections,
    Total_Issues,
    LAG(Total_Issues) OVER (ORDER BY Month_Year) AS Prev_Month_Issues,
    Total_Issues - LAG(Total_Issues) OVER (ORDER BY Month_Year) AS MoM_Issue_Diff,
    Closure_Rate_Pct,
    Monthly_Water_Excess_L,
    SUM(Monthly_Water_Excess_L) OVER (ORDER BY Month_Year) AS Cumulative_Water_Excess_L
FROM Monthly_Stats
ORDER BY Month_Year;

-- 2. Farm Ranking & % Share of Total Issues (DENSE_RANK + SUM OVER)
WITH Farm_Summary AS (
    SELECT
        Farm_Name,
        SUM(CASE WHEN Issue_Category <> 'No Issue' THEN 1 ELSE 0 END) AS Total_Issues,
        SUM(CASE WHEN CAPA_Status = 'Overdue' THEN 1 ELSE 0 END) AS Overdue_CAPAs,
        SUM(CASE WHEN Water_Variance_L > 0 THEN Water_Variance_L ELSE 0 END) AS Total_Water_Excess_L
    FROM quality_logs
    GROUP BY Farm_Name
)
SELECT
    Farm_Name,
    Total_Issues,
    ROUND(100.0 * Total_Issues / SUM(Total_Issues) OVER (), 1) AS Share_Of_Issues_Pct,
    DENSE_RANK() OVER (ORDER BY Total_Issues DESC) AS Issue_Rank,
    Overdue_CAPAs,
    Total_Water_Excess_L,
    DENSE_RANK() OVER (ORDER BY Total_Water_Excess_L DESC) AS Water_Excess_Rank
FROM Farm_Summary
ORDER BY Issue_Rank, Water_Excess_Rank;

-- 3. Top 2 Recurring Issue Categories per Farm (PARTITION BY + ROW_NUMBER)
WITH Farm_Issues AS (
    SELECT
        Farm_Name,
        Issue_Category,
        COUNT(*) AS Issue_Count,
        SUM(CASE WHEN Water_Variance_L > 0 THEN Water_Variance_L ELSE 0 END) AS Total_Excess_L
    FROM quality_logs
    WHERE Issue_Category <> 'No Issue'
    GROUP BY Farm_Name, Issue_Category
),
Ranked_Issues AS (
    SELECT
        Farm_Name,
        Issue_Category,
        Issue_Count,
        Total_Excess_L,
        ROW_NUMBER() OVER (
            PARTITION BY Farm_Name
            ORDER BY Issue_Count DESC, Total_Excess_L DESC
        ) AS rn
    FROM Farm_Issues
)
SELECT
    Farm_Name,
    rn AS Priority_Rank,
    Issue_Category,
    Issue_Count,
    Total_Excess_L
FROM Ranked_Issues
WHERE rn <= 2
ORDER BY Farm_Name, Priority_Rank;

-- 4. Rolling 3-Inspection Moving Average of Water Variance per Farm (ROWS BETWEEN)
SELECT
    Farm_Name,
    Inspection_Date,
    Record_ID,
    Issue_Category,
    Water_Variance_L,
    ROUND(
        AVG(Water_Variance_L) OVER (
            PARTITION BY Farm_Name
            ORDER BY Inspection_Date, Record_ID
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ),
        1
    ) AS Rolling_3_Avg_Variance_L
FROM quality_logs
WHERE Farm_Name = 'Farm C'
ORDER BY Inspection_Date DESC, Record_ID DESC
LIMIT 10;
