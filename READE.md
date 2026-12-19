# Poultry Farm Quality Assurance & Water Efficiency Analysis

An end-to-end data analytics portfolio project (**Excel Power Query → SQLite → Power BI**) transforming six months of poultry farm QA inspection logs into actionable insights on **CAPA closure performance**, **recurring non-conformities**, and **water consumption variance**.

> **Author:** Bassem Mareei — Quality Assurance & Data Analytics  
> **Tools:** Microsoft Excel, Power Query, SQL (SQLite), Power BI (Star Schema & DAX)  
> **Note:** This project uses a realistic synthetic portfolio dataset modeled on multi-farm poultry QA operations (`June 2026 – November 2026`).

---

## 1. Business Problem
Managing quality assurance across multiple poultry farms requires balancing food-safety compliance (HACCP, Biosecurity, QMS, ISO 22000) with resource efficiency. Raw inspection logs contained duplicate records, inconsistent naming/date formats, and no standardized KPIs—making it hard for management to answer three key questions:
1. Which farms lag behind in closing **CAPA** (Corrective and Preventive Actions) on time?
2. Which **recurring issue categories** drive the highest operational risk?
3. How much **excess water** is linked to maintenance issues like `Water Leakage` after adjusting for farm bird capacity?

---

## 2. Dataset Overview
- **Scope:** 4 poultry farms (`Farm A` – `Farm D`), total capacity **440,000 birds**
- **Period:** June 2, 2026 – November 28, 2026 (6 months)
- **Records:** `183` raw rows → **`180` unique inspections** after Power Query deduplication
- **Audit Types:** Routine QMS, HACCP Check, Biosecurity, ISO 22000

---

## 3. Methodology (End-to-End Pipeline)

| Stage | Tool | Key Activities |
| --- | --- | --- |
| **1. Data Cleaning** | Excel (Power Query) | Removed 3 duplicate `Record_ID` rows, trimmed & standardized `Farm_Name` and `CAPA_Status`, unified mixed date formats (`DD/MM/YYYY` & `YYYY-MM-DD`), added `Water_Variance_L`, `Water_Status`, and `Month_Year`. |
| **2. Exploratory KPIs** | Excel (PivotTables) | Built dynamic KPI summary formulas (`COUNTIF`, `AVERAGEIF`, `SUMIF`) and interactive slicers by farm and audit type. |
| **3. SQL Analysis** | SQLite | Loaded cleaned data into `quality_logs` and `farms` tables. Executed basic queries (`GROUP BY`, `HAVING`), conditional KPIs (`CASE WHEN`), normalized joins (`INNER JOIN`), and window functions (`LAG`, `DENSE_RANK`, `ROW_NUMBER`, rolling 3-inspection moving average). |
| **4. Data Modeling & BI** | Power BI & DAX | Built a Star Schema (`Dim_Date`, `Dim_Farms` → `Cleaned_Quality_Logs`), authored 9 explicit DAX measures (`DIVIDE`, `CALCULATE`, `DATEADD`), applied a custom JSON executive theme, and designed an interactive 16:9 dashboard. |

---

## 4. Key Insights & Findings

- **Overall QA Performance:** Out of **180** inspections, **138** identified non-conformities (`42` compliant `No Issue`). Overall **CAPA Closure Rate** reached **83.3%** (`115` Closed, `13` Overdue, `10` In Progress) with an average closure time of **7.6 days**.
- **Two Farms Drive Two-Thirds of Issues:** **Farm C** (`47` issues, `34.1%`) and **Farm A** (`46` issues, `33.3%`) together account for **67.4%** of all recorded non-conformities.
- **Closure Rate Gap:** **Farm A** leads CAPA closure (**89.1%**), followed by **Farm B** (**87.0%**) and **Farm C** (**80.9%**), while **Farm D** trails at **72.7%** (`16/22` closed).
- **Water Leakage Drives 64.3% of Total Excess Water:** Just **33 `Water Leakage` records** generated **23,902 L** of excess water (average variance **`+724.3 L`**), compared to **`+50.6 L`** across the remaining 147 records (**13,252 L**). Total cumulative excess reached **37,154 L**.
- **Monthly Peak & Backlog:** **October 2026** recorded the highest issue count (**26**, `+8` MoM) and the lowest closure rate (**76.9%**). **November 2026** hit the highest monthly excess water (**8,019 L**).

### Farm Summary Table

| Farm | Region | Capacity (Birds) | Total Issues | Share of Issues | CAPA Closure % | Overdue CAPAs | Excess Water (L) | Excess / 10k Birds (L) |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **Farm C** | Wadi El-Natrun | 140,000 | 47 | 34.1% | 80.9% | 5 | 14,258 | 1,018.4 |
| **Farm A** | Nubaria | 120,000 | 46 | 33.3% | 89.1% | 3 | 12,186 | 1,015.5 |
| **Farm B** | Sadat City | 95,000 | 23 | 16.7% | 87.0% | 2 | 5,478 | 576.6 |
| **Farm D** | Badr City | 85,000 | 22 | 15.9% | 72.7% | 3 | 5,232 | 615.5 |

---

## 5. Recommendations
1. **Preventive Water Maintenance on Farm C & Farm A:** Prioritize pipeline and nipple-drinker inspections—eliminating recurring `Water Leakage` in Farm C alone (`15` incidents, `10,530 L`) addresses over a quarter of total system excess.
2. **CAPA Follow-Up SLA on Farm D:** Introduce weekly escalation reviews for overdue actions in Farm D to close the gap from `72.7%` toward the `85%+` benchmark.
3. **Standardize Pre-Audit Checks Before Peak Months:** Schedule targeted `Ventilation` and `Feed Storage` checks ahead of October/November operational surges.

---

## 6. Repository Structure

```text
poultry-qa-data-analysis/
├── README.md
├── data/
│   ├── Poultry_QA_Portfolio_Dataset.xlsx   # Raw synthetic dataset (183 rows)
│   └── Poultry_QA_Cleaned_Day2.xlsx        # Power Query cleaned output (180 rows)
├── excel/
│   └── Poultry_QA_KPIs_Day3.xlsx           # PivotTables & KPI dashboard
├── sql/
│   ├── poultry_qa_day4.db                  # SQLite database (quality_logs + farms)
│   ├── day4_basic_queries.sql              # SELECT, WHERE, GROUP BY, HAVING
│   ├── day5_advanced_queries.sql           # CASE WHEN & INNER JOIN KPIs
│   └── day6_window_functions.sql           # LAG, DENSE_RANK, ROW_NUMBER, Rolling Avg
├── powerbi/
│   ├── Poultry_QA_Dashboard.pbix           # Interactive Power BI report
│   ├── day7_powerbi_dax_measures.txt       # Dim_Date & 9 DAX measures
│   └── day8_poultry_qa_theme.json          # Custom JSON executive theme
└── images/
    ├── dashboard_overview.png              # Executive Overview screenshot
    └── data_model_star_schema.png          # Star Schema model screenshot
```

---

## 7. Dashboard Preview

![Executive Dashboard Overview](images/dashboard_overview.png)
![Power BI Star Schema Data Model](images/data_model_star_schema.png)

---

## 8. Connect
- **GitHub:** [github.com/bassemmareei](https://github.com/bassemmareei)
- **Email:** bassem.mareei@gmail.com

