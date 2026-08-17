# Power BI Dashboard Design — Global Superstore (4 Pages)

Power BI Desktop file (.pbix) is a binary desktop-application format and can't be generated
directly here — follow this spec inside Power BI Desktop using the data model and DAX
measures from files 01 and 02 in this folder. Every element below is backed by real numbers
already validated in the Python EDA (see `05_Python/02_EDA.ipynb`) and SQL queries
(`03_SQL/05_Analysis_Queries.sql`).

---

## PAGE 1 — Executive Overview

**Top KPI card row (5 cards):**
Total Sales ($12.64M) | Total Profit ($1.47M) | Total Orders (25,035) | Total Customers (4,873) | Profit Margin % (11.6%)

**Visuals:**
- Line/Area chart: Sales & Profit trend by Year (2011–2014) — dual measure
- Clustered column: Sales by Category (Technology, Furniture, Office Supplies)
- Map or Bar chart: Sales by Region
- Slicers: Year, Region, Category (top of page, applies to whole page)

---

## PAGE 2 — Sales & Product Analysis

**Visuals:**
- Bar chart: Sales by Sub-Category (17 sub-categories)
- Top 10 Products table (by Sales) with conditional formatting on Profit column (red/green)
- Bottom 10 Products table (loss-making, sorted ascending by Profit)
- Scatter plot: Sales vs Profit per Product (bubble size = Quantity) — quickly spots
  high-sales/low-profit outliers (e.g. Tables sub-category, Smart Phones)
- Discount vs Profit Margin chart (banded: 0%, 1-10%, 11-20%, 21-30%, 31-50%, 51%+)
- Slicer: Category, Sub-Category

---

## PAGE 3 — Customer & Regional Analysis

**Visuals:**
- Filled map: Sales by Country
- Bar chart: Sales & Profit by Region
- Donut chart: Sales by Segment (Consumer / Corporate / Home Office)
- Top 10 Customers table (Sales, Profit, Order Count)
- Slicer: Country, Segment, Market

---

## PAGE 4 — Profitability & Recommendations

**Visuals:**
- Table: Loss-making Sub-Categories & Products (Tables sub-category is the clearest
  example — negative total profit)
- Bar chart: Discount Band vs Total Profit (shows profit turns negative above ~20-30% discount)
- Table: High-Sales-but-Loss-Making products (from `03_Analysis.ipynb` — 184 such products found)
- Text box / Key Findings panel (static text, pulled from `08_Insights/Business_Insights.md`)
- Text box: Recommendations panel

---

## Interactivity & Formatting Standards

- **Slicers**: Year, Region, Category, Segment — synced across pages where relevant
- **Tooltips**: custom tooltip page showing Order_Priority breakdown on hover over Region visuals
- **Drill-through**: from Page 1 "Category performance" chart → drill-through to Page 2 filtered by that Category
- **Conditional formatting**: Profit columns in tables use red (negative) / green (positive) data bars
- **Typography**: Segoe UI, consistent 10-11pt for tables, 14-16pt for titles
- **Color palette**: `#2E86AB` (blue, Sales), `#E76F51` (orange, Profit), `#E63946` (red, Loss), `#2A9D8F` (green, Positive)
- **Minimal clutter**: max 4-5 visuals per page, consistent margins, no unnecessary 3D or decorative elements
