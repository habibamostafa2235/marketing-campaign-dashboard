# Marketing Campaign Performance Dashboard
 
**Business question: Which channels earn their budget?**
 
A 5-page Power BI dashboard built on SQL Server data. It analyzes revenue, ad spend, ROAS, engagement, audience and time patterns across 8 marketing channels and 32 campaigns.
 
![Home](Image/Home.png)
 
![Overview](Image/Overview.png)
 
![Campaign & Channel](Image/campaign_channel.png)
 
![Audience & Time](Image/audience_time.png)
 
![Insights](Image/insights.png)
 
---
 
## Dataset
 
| | |
|---|---|
| **Source** | SQL Server table `dbo.marketing_dashboard_data` |
| **Size** | 3,000 rows, 30 columns |
| **Period** | Aug 2025 - Jul 2026 (the first record is 31 Jul 2025, so July 2025 holds a single day) |
| **Channels** | Google Ads, Facebook Ads, Instagram Ads, TikTok Ads, YouTube Ads, LinkedIn Ads, Email, SEO |
| **Campaigns** | 32 |
 
Email and SEO have zero spend, so they are treated as organic channels and compared separately from paid channels.
 
---
 
## Tools
 
- **SQL Server**: analysis queries (CTEs, window functions, views)
- **Power Query**: data shaping and dimension tables
- **Power BI + DAX**: star schema model and measures
- **Figma**: page backgrounds and layout design
 
---
 
## Dashboard Pages
 
| Page | Purpose |
|---|---|
| **Home** | Cover page with navigation to every section |
| **Overview** | Headline KPIs, revenue vs spend trend, Paid ROAS by channel, top campaigns, clicks by device |
| **Campaign & Channel** | Channel and campaign breakdown (revenue, spend, ROAS, CPC, CTR), CTR by campaign, conversion rate by channel, spend vs revenue |
| **Audience & Time** | Revenue by age segment and region, conversions by gender, average daily revenue by day of week |
| **Insights** | Key findings and recommendations |
 
---
 
## Data Model
 
Star schema with `Fact_table` at the center, related one-to-many to:
 
`age_DIM` | `campaign_DIM` | `Channel_DIM` | `device_DIM` | `gender_DIM` | `region_DIM` | `calendar_DIM`
 
Ratios are never averaged across rows. They are always calculated from totals (SUM / SUM), for example:
 
```DAX
Paid ROAS =
DIVIDE(
    CALCULATE(SUM(Fact_table[revenue]), Fact_table[spend] > 0),
    SUM(Fact_table[spend])
)
 
CTR = DIVIDE(SUM(Fact_table[clicks]), SUM(Fact_table[impressions]))
```
 
All DAX measures were validated against the SQL results (Total Revenue, Total Spend, Paid ROAS, Clicks, Conversions).
 
---
 
## Headline Numbers
 
| Metric | Value |
|---|---|
| Total Revenue | 1,827,702 |
| Total Spend | 463,282 |
| Paid ROAS | 1.43 |
| Total Conversions | 24,869 |
| CTR | 2.69% |
| Conversion Rate | 3.26% |
 
---
 
## Key Findings
 
1. **Email drives ~57% of revenue** (1.04M of 1.83M) with zero ad spend, and has the highest conversion rate (4.83%).
2. **YouTube has the best paid ROAS (3.24)**, stable across 2025 and 2026, but receives only ~1.4% of total spend.
3. **LinkedIn is the weakest paid channel**: 0.45 in revenue per 1 spent vs a 1.43 paid average, declining from 0.46 to 0.43.
4. **Google generates the highest revenue among paid channels** (205K spend, 322K revenue), with ROAS improving from 1.53 to 1.61.
5. **Middle-aged and Young audiences generate the most revenue** (728K and 702K); Senior is lowest (398K).
6. **Wednesday has the highest average daily revenue** (5.9K vs 4.2K on Thursday), based on one year of data.
 
## Recommendations
 
These are suggestions to test, not conclusions proven by the data.
 
1. Review LinkedIn's budget, since it returns less than it costs and is trending down.
2. Test a gradual budget increase on YouTube while monitoring ROAS, as returns may fall at scale.
3. Keep investing in Email and evaluate it separately from paid channels.
4. Test campaign timing around Wednesdays; the pattern comes from a single year of data.
5. Monitor Google Ads closely: it is the largest paid channel and its ROAS is improving.
 
---
 
## Methodology Notes
 
- **Paid ROAS** only includes rows where `spend > 0`. ROAS measures revenue per unit of spend, not profit.
- **2025 is a partial year**, so year-over-year growth in totals is not a fair comparison. ROAS is used for fair comparison instead.
- Revenue by age, gender and region is not divided by spend (spend is not allocated to audiences), so those views show where revenue comes from, not which audience is most efficient.
- Weekday comparisons use **average daily revenue**, not totals.
 
---
 
## Repository Structure
 
```
marketing-campaign-dashboard/
├── README.md
├── marketing.pbix
├── SQL Analysis Script.sql
└── Image/
    └── dashboard page screenshots
```
 
---
 
## Author
 
**Habiba Mostafa** | Junior Data Analyst | Power BI, SQL, DAX, Excel, Python
 
[LinkedIn](https://www.linkedin.com/in/habiba-mostafa-144043327/) | [GitHub](https://github.com/habibamostafa2235)
 
