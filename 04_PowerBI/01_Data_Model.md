# Power BI Data Model — Global Superstore

## Why Star Schema (Hinglish explanation)

Saara data ek hi flat table mein daal ke random charts banane ke bajaye, hum **star schema**
follow kar rahe hain — yeh Power BI ka industry-standard best practice hai. Isse:
- Filters/slicers fast kaam karte hain
- DAX measures simple aur reusable rehte hain
- Model easily extendable hai (naye columns/tables add karna aasan)

## Tables to Import

Import `02_Cleaned_Data/Global_Superstore_Cleaned.xlsx` (or connect directly to the
`global_superstore` MySQL database built in Phase 4) and split into these tables:

### 1. Fact_Sales (Fact Table)
Grain: one row = one product line item in one order.

| Column | Source |
|---|---|
| Row_ID | Row_ID |
| Order_ID | Order_ID |
| Order_Date | Order_Date |
| Ship_Date | Ship_Date |
| Ship_Mode | Ship_Mode |
| Order_Priority | Order_Priority |
| Customer_ID | Customer_ID (FK) |
| Product_ID | Product_ID (FK) |
| Country, State, City, Region, Market, Market2 | (FK to Dim_Location, or kept flat if not normalizing in PBI) |
| Sales | Sales |
| Quantity | Quantity |
| Discount | Discount |
| Profit | Profit |
| Shipping_Cost | Shipping_Cost |

### 2. Dim_Customer
`Customer_ID` (key), `Customer_Name`, `Segment`

### 3. Dim_Product
`Product_ID` (key), `Product_Name`, `Category`, `Sub_Category`

### 4. Dim_Location
`Location_ID` (key, surrogate — create via Power Query "Group By" on Country/State/City/Region), `Country`, `State`, `City`, `Region`, `Market`, `Market2`

### 5. Dim_Date
Build using Power Query "New Table" or DAX `CALENDAR()`:
```dax
Dim_Date =
CALENDAR(DATE(2011,1,1), DATE(2015,1,31))
```
Then add calculated columns: Year, Month, MonthName, Quarter, YearMonth, DayName.
Mark this table as a **Date Table** (Table Tools → Mark as Date Table) using `Date` column.

## Relationships

| From | To | Cardinality | Direction |
|---|---|---|---|
| Fact_Sales[Customer_ID] | Dim_Customer[Customer_ID] | Many-to-One | Single |
| Fact_Sales[Product_ID] | Dim_Product[Product_ID] | Many-to-One | Single |
| Fact_Sales[Location_ID] | Dim_Location[Location_ID] | Many-to-One | Single |
| Fact_Sales[Order_Date] | Dim_Date[Date] | Many-to-One | Single |

All relationships: **Single direction**, cross-filter from Dimension → Fact only
(standard star schema practice — avoids ambiguous filter paths).

## Import steps in Power BI Desktop

1. Get Data → Excel/CSV → select `Global_Superstore_Cleaned.xlsx`
   (or Get Data → MySQL Database → `global_superstore` if using the SQL model from Phase 4)
2. In Power Query Editor, split into the 4 tables above using **Reference** + **Remove Columns** + **Remove Duplicates**
3. Load all 5 tables (Fact_Sales + 4 dimensions)
4. Go to Model view, drag relationships as per the table above
5. Create Dim_Date via DAX `CALENDAR()`, mark as date table
6. Build measures (see `02_DAX_Measures.txt`)
