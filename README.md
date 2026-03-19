# NeoFlow: Neobank Customer Acquisition & Funnel Analytics

## Overview

This project analyzes user acquisition, funnel conversion, and transaction behaviour for a simulated neobank ("NeoFlow"), answering the kind of questions growth and product analytics teams at companies like Monzo, Revolut, and Starling work on daily.

**Tools:** PostgreSQL 16, VSCode  
**Dataset:** 500 users, 8 marketing campaigns, 1,034 funnel events, 1,193 transactions

## Business Questions Explored

1. **Which marketing channels bring in the most users — and are they the right users?**
2. **Where do users drop off in the signup-to-transaction funnel?**
3. **Which channels and countries produce the highest-value transacting users?**
4. **Who are our power users, and what do their spending patterns look like?**

## Key Findings

### Channel Acquisition vs Conversion: Volume ≠ Quality

TikTok drives the highest user volume (100 signups), but **organic and referral channels deliver significantly better conversion rates** — converting over 31% of signups to active transacting users, compared to just 28% for TikTok and 21.6% for YouTube.

| Channel    | Users | Conversion Rate |
|------------|-------|-----------------|
| Organic    | 43    | 32.6%           |
| Referral   | 67    | 31.3%           |
| Google Ads | 83    | 31.0%           |
| TikTok     | 100   | 28.1%           |
| YouTube    | 74    | 21.6%           |

**Insight:** High-volume paid channels bring awareness, but organic and referral users are more likely to become active customers. Budget reallocation toward referral incentives and SEO could improve overall ROI.

### Funnel Drop-Off: 20% of Users Never Start KYC

Of 500 signups, approximately 100 users (20%) never even began the KYC process. This represents a significant UX friction point — these users downloaded the app and created an account but were lost before taking any meaningful action.

### Geography: Spain and Ireland Punch Above Their Weight

While the UK leads in absolute user count (153), **Spain has the highest country-level conversion rate at 35.3%**, followed closely by Ireland at 35.2%. France has the lowest at 16.2%.

### Transaction Patterns

- **1,193 total transactions** across 142 active users (28.4% of all signups)
- Medium-sized transactions (£50–199) account for the majority of volume
- Google Ads users generate the highest total revenue (£35,395), but referral users generate nearly as much (£30,210) with fewer transactions — indicating higher per-transaction value

## Project Structure

```
neoflow-project/
├── README.md              # This file
├── setup/
│   └── neoflow_setup.sql  # Database schema + sample data
├── analysis.sql           # All analytical queries (commented)
```

## How to Run

1. Install PostgreSQL
2. Create the database:
   ```bash
   createdb neoflow
   psql neoflow -f setup/neoflow_setup.sql
   ```
3. Open `analysis.sql` in VSCode or any SQL editor connected to the `neoflow` database
4. Run queries section by section

## SQL Concepts Demonstrated

- **JOINs:** INNER JOIN and LEFT JOIN across 3+ tables
- **Aggregation:** COUNT, SUM, AVG with GROUP BY and HAVING
- **CASE expressions:** User and transaction segmentation
- **CTEs:** Multi-step funnel analysis and conversion rate calculations
- **Window functions:** User ranking, running totals, ROW_NUMBER with PARTITION BY
- **Subqueries:** Dynamic filtering against calculated thresholds
- **LEFT JOIN + IS NULL:** Identifying users who dropped off at each funnel stage

## Recommendations

Based on the analysis, three actions would improve NeoFlow's growth metrics:

1. **Reallocate 20% of TikTok/YouTube budget to referral program** — referral users convert at higher rates and generate more revenue per transaction
2. **Investigate the KYC drop-off** — 20% of users abandon before starting KYC, suggesting friction in the onboarding UX
3. **Focus retention efforts on UK and Germany** — they represent 53% of signups but have below-average conversion rates, indicating high potential upside
