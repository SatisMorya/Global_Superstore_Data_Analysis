# Business Insights — Global Superstore Sales & Profitability Analysis

## Executive Summary

Global Superstore generated **$12.64M in sales** and **$1.47M in profit** (11.6% margin)
across 51,290 transactions from 2011–2014, growing sales 90.3% over the period. However,
profitability is uneven: **24.5% of all line items lose money**, one entire sub-category
(Tables) is net-loss, and heavy discounting (>20-30%) consistently erodes margin. The
findings below separate what the data actually shows from recommended next steps.

---

### Key Finding 1 — Growth is real, but revenue quality (profit conversion) is not improving proportionally
**Evidence:** Sales grew from $2.26M (2011) to $4.30M (2014), a 90.3% increase, while
profit grew from $249K to $504K — a 102.5% increase (see `yearly` figures in
`results_cache.json`). Profit grew faster than sales, showing margin has slightly improved,
but 24.5% of individual line items are still loss-making.
**Business Impact:** Overall profitability is healthy and improving, but a meaningful share
of transactions actively work against margin — this is money left on the table even in
profitable years.
**Recommendation:** Investigate the loss-making 24.5% segment specifically (by discount
band and product) rather than only tracking aggregate top-line growth.

### Key Finding 2 — Discounting above ~20% reliably turns transactions unprofitable
**Evidence:** Average profit margin falls from 26.5% (0% discount) to 13.8% (11-20%
discount) to **-3.9% (21-30% discount)**, and further to -115.0% at 51%+ discount.
Overall Discount-Profit correlation is -0.32.
**Business Impact:** Discounts beyond ~20% are not just "less profitable" — they cross
into active losses on those transactions, at the line-item level.
**Recommendation:** Cap standard discretionary discounts around 15-20% except for
explicitly approved clearance/end-of-life inventory, and monitor the 21%+ discount band
as a distinct risk category.

### Key Finding 3 — Tables sub-category is a structural loss-maker
**Evidence:** Tables is the only one of 17 sub-categories with net negative profit
(-$64,083) despite having real sales volume, per the Sub-Category profit breakdown.
**Business Impact:** Every Table sold is, in aggregate, being subsidized by other
product lines rather than contributing to profit.
**Recommendation:** Review Tables pricing, supplier cost, and discount policy
specifically — this single sub-category is an identifiable, fixable drag on margin.

### Key Finding 4 — A small number of "high-sales, high-loss" products distort category performance
**Evidence:** 184 products have above-median sales but negative total profit — led by
Samsung Smart Phone Cordless ($48,654 sales / -$198 profit) and Motorola Smart Phone
Cordless ($38,935 sales / -$4,447 profit).
**Business Impact:** These products look successful on a sales-only dashboard but are
quietly destroying margin; without profit-aware reporting they'd stay hidden.
**Recommendation:** Add profit (not just sales) to every product-level review; flag any
product in the top sales quartile with negative profit for pricing/discount review.

### Key Finding 5 — Revenue is concentrated in a relatively small customer base
**Evidence:** The top 20% of customers (974 of 4,873) generate 50.5% of total sales
(Pareto analysis, `03_Analysis.ipynb`). Top 5 customers alone each contribute $35K-$40K.
**Business Impact:** A meaningful share of revenue depends on retaining a concentrated
group of high-value customers — losing even a handful of them is a real revenue risk.
**Recommendation:** Build a retention/account-management focus for the top-quartile
customer segment rather than spreading marketing spend evenly across all customers.

### Key Finding 6 — Consumer segment and Technology category are the strongest combination
**Evidence:** Consumer segment leads both sales ($6.51M) and profit ($749,240); Technology
category leads category profit ($663,779) despite Furniture having higher sales ($4.11M
vs Technology's $4.74M is close, but Furniture profit is only $285,205).
**Business Impact:** Furniture converts sales to profit far less efficiently than
Technology or Office Supplies — every dollar of Furniture sales returns less profit than
the other two categories.
**Recommendation:** Prioritize Technology and Office Supplies for growth investment;
audit Furniture's cost structure and discount practices before scaling it further.

### Key Finding 7 — Standard Class shipping dominates volume and profit; Same Day is the weakest performer
**Evidence:** Standard Class handles ~60% of orders (30,775 of 51,290) and delivers the
highest total profit ($890,596). Same Day has both the lowest volume (2,701 orders) and
lowest total profit ($76,173).
**Business Impact:** Shipping-mode profitability isn't purely a function of speed;
Same Day's low profit may reflect high service cost relative to the sales it generates.
**Recommendation:** Review Same Day shipping cost structure and whether it should be
priced differently or offered more selectively (e.g. by order value threshold).

---

## Areas Explicitly Not Covered by This Data
- Customer satisfaction/NPS, return rates, and marketing spend were not present in this
  dataset — recommendations above are based solely on sales, profit, discount, and
  shipping data as recorded.
- "Business opportunities/risks" in the Business Questions file are directional reads
  of the data, not projections — they should be validated with additional data before
  being treated as forecasts.
