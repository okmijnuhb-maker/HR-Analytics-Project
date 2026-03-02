# HR Analytics — Employee Attrition Analysis

A data analysis project to identify the root causes of employee attrition using SQL, Power BI, and Excel.

---

## 📂 Files

| File | Description |
|------|-------------|
| `HR_Analytics_Final_SQL.sql` | SQL queries — cleaning, analysis, views & stored procedure |
| `HR_Analytics_Dashboard.pbix` | Power BI interactive dashboard |
| `HR_Analytics_Project_Report.docx` | Full project report |
| `IBM_cleaned_data.csv` | Cleaned dataset (1,470 employees) |

---

## 🛠️ Tools Used
SQL (MySQL) • Power BI • Excel • Word

---

## 🔍 What I Did

- Cleaned and standardized raw HR data — handled nulls, duplicates, and text inconsistencies
- Created derived columns: `AgeGroup`, `IncomeBand`, `TenureBand`
- Analyzed attrition by department, overtime, salary, promotion history, and job satisfaction
- Built an **Attrition Risk Score** to flag High / Medium / Low risk employees
- Segmented workforce into a **Talent Matrix** (Retain / Review Pay / Monitor / Develop)
- Created reusable **Views** and a **Stored Procedure** for department-level attrition reporting

---

## 🗄️ SQL Work

| Concept | What I Did |
|--------|------------|
| **Data Cleaning** | Null checks, duplicate detection, range validation, text standardization |
| **Feature Engineering** | Created `AgeGroup`, `IncomeBand`, `TenureBand` using `CASE WHEN` |
| **Exploratory Analysis** | Attrition rate, dept breakdown, avg income by job role using `GROUP BY` & `AGGREGATE` functions |
| **Window Functions** | `RANK()`, `DENSE_RANK()`, `NTILE()`, `LAG()`, `PERCENT_RANK()`, `SUM() OVER()` for income ranking and salary gap analysis |
| **CTEs** | Multi-step attrition risk scoring and department-level summaries |
| **Subqueries** | Employees earning above dept average; top earner per job role |
| **Stored Procedure** | `GetDeptAttrition(dept_name)` — reusable procedure to pull attrition stats for any department |
| **Views** | `high_risk_employees`, `dept_summary`, `salary_band_summary` |

---

## 📊 Power BI Work

| Concept | What I Did |
|--------|------------|
| **Data Connection** | Connected cleaned CSV dataset to Power BI |
| **DAX Measures** | Created measures for Attrition Rate, Headcount, Avg Income, Avg Tenure |
| **Visuals** | Bar charts, donut charts, KPI cards, matrix table, slicers |
| **Attrition Analysis** | Breakdown by Department, Job Role, Age Group, Gender, Income Band |
| **Overtime Impact** | Side-by-side comparison of attrition rate for overtime vs non-overtime |
| **Filters & Slicers** | Interactive filters by Department, Gender, Job Role for drill-down analysis |
| **Dashboard Design** | Single-page executive dashboard with clean layout for HR stakeholders |

---

## 📊 Key Findings

- Out of **1,470 employees**, **237 left** — an overall attrition rate of **16.1%**
- **Sales** had the highest attrition at **20.6%**, followed by HR at **19.0%** and R&D at **13.8%**
- Overtime employees had a **30.5% attrition rate** vs only **10.4%** without — nearly 3x higher
- Employees who left earned an average of **₹4,787/month** vs **₹6,833** for those who stayed — a **30% income gap**
- Employees with low job satisfaction (score ≤ 2) had a **19.7% attrition rate**
- Employees with poor work-life balance had a **19.6% attrition rate**
- Employees who received **0 training sessions** had the highest attrition at **27.8%**
- **462 long-tenure employees** are underpaid (5+ years, income < 6,000) — a key retention risk group

---

## ✅ Recommendations

1. **Address overtime urgently** — 30.5% of overtime workers leave vs 10.4% without; redistribute workloads or increase headcount
2. **Focus on Sales department** — 20.6% attrition is above company average; review incentive structure and target-setting
3. **Close the income gap** — Employees who left earned ₹2,046 less on average; conduct a compensation benchmarking review
4. **Review pay for 462 underpaid veterans** — Long-serving employees earning below ₹6,000 are an overlooked but significant retention risk
5. **Increase training frequency** — Employees with 0 training sessions leave at 27.8%; even 1 session drops this to 12.7%
6. **Improve job satisfaction and work-life balance** — Both show ~19–20% attrition rates; flexible work policies and engagement programs are recommended

---

## 👩‍💻 Author
J. Charan Reddy
-Aspiring Data Analyst
