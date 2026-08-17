# Business Questions — Answered from Actual Dataset

All figures below are computed directly from `02_Cleaned_Data/Global_Superstore_Cleaned.csv`
(51,290 rows, 2011–2014). See `05_Python/02_EDA.ipynb` and `03_Analysis.ipynb` for the code.

---

**1. What are the overall sales and profit trends?**
Total Sales = **$12,642,905** | Total Profit = **$1,467,457** (11.6% margin).
Sales grew every year: $2.26M (2011) → $2.68M (2012) → $3.41M (2013) → $4.30M (2014) —
a **90.3% increase** from 2011 to 2014. Profit grew in lockstep ($249K → $504K).

**2. Which regions generate the most revenue?**
**Central** region leads with **$2,822,399** in sales, ahead of the other 12 regions.

**3. Which regions are most profitable?**
**Central** is also the most profitable region. No region posted an overall loss —
all 13 regions were net-profitable for the period.

**4. Which categories perform best?**
By sales: **Technology** ($4.74M) > Furniture ($4.11M) > Office Supplies ($3.79M).
By profit: **Technology** ($663,779) is the most profitable category, followed by
Office Supplies ($518,474) and Furniture ($285,205) — Furniture generates strong sales
but converts to profit far less efficiently.

**5. Which sub-categories are underperforming?**
**Tables** is the only sub-category with a net loss: **-$64,083** in total profit
across the whole period, despite meaningful sales volume.

**6. Which products generate the most profit?**
Top 5: Canon imageCLASS 2200 Advanced Copier (+$25,200), Cisco Smart Phone Full Size
(+$17,239), Motorola Smart Phone Full Size (+$17,027), Hoover Stove Red (+$11,652),
Sauder Classic Bookcase (+$10,672).

**7. Which products generate losses?**
Worst 5: Cubify CubeX 3D Printer Double Head (-$8,880), Lexmark MX611dhe Printer
(-$4,590), Motorola Smart Phone Cordless (-$4,447), Cubify CubeX 3D Printer Triple
Head (-$3,840), Bevis Computer Table (-$3,510).

**8. Which customers contribute the most revenue?**
Top 5 by sales: Tom Ashbrook ($40,489), Tamara Chand ($37,453), Greg Tran ($35,552),
Christopher Conant ($35,187), Sean Miller ($35,170). A Pareto check shows the
**top 20% of customers (974 of 4,873) contribute 50.5% of total sales**.

**9. Which customer segment is most valuable?**
**Consumer** segment leads on both sales ($6.51M) and profit ($749,240), followed by
Corporate ($3.82M sales / $441,208 profit) and Home Office ($2.31M sales / $277,009 profit).

**10. Which countries perform best?**
Top 5 by sales: United States ($2.30M), Australia ($925K), France ($859K),
China ($701K), Germany ($629K).

**11. Which shipping mode is most frequently used?**
**Standard Class** — used in 30,775 of 51,290 line items (~60%), far ahead of
Second Class (10,309), First Class (7,505), and Same Day (2,701).

**12. Which shipping mode is most profitable?**
**Standard Class** is also the most profitable in absolute terms ($890,596 total
profit) simply due to volume; **Same Day** is the least profitable ($76,173).

**13. Does discount affect profitability?**
Yes, clearly and negatively. Correlation between Discount and Profit = **-0.32**
(moderate negative). Broken into bands:
- 0% discount → 26.5% avg margin, +$1.77M total profit
- 1–10% → 17.1% avg margin
- 11–20% → 13.8% avg margin
- 21–30% → **-3.9% avg margin** (turns negative here)
- 31–50% → -33.8% avg margin, -$380,945 total profit
- 51%+ → -115.0% avg margin, -$412,582 total profit

Profitability turns negative once discounts exceed ~20-30%.

**14. Which products have high sales but low profit?**
**184 products** have above-the-75th-percentile sales but negative total profit.
Worst cases: Samsung Smart Phone Cordless ($48,654 sales / -$198 profit), Motorola
Smart Phone Cordless ($38,935 sales / -$4,447 profit), Hoover Stove White ($32,845
sales / -$2,181 profit).

**15. What are the major business opportunities?**
- Technology category and Consumer segment are the strongest combination of scale + profitability — room to expand further.
- Top 20% customers already drive half the revenue — a loyalty/account-management program targeting them could grow wallet share.
- Countries beyond the US (Australia, France, China, Germany) already show strong revenue — expansion potential in these markets.

**16. What are the major business risks?**
- **24.5% of all line items are loss-making** — a real profitability drag hidden inside overall positive totals.
- The **Tables** sub-category and several Phone/Printer products lose money consistently.
- Heavy discounting (>20-30%) reliably erodes margin — 184 products are high-revenue but loss-making, likely over-discounted.
- **Same Day** shipping is the least profitable mode despite presumably higher cost-to-serve.
