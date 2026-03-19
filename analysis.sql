-- ============================================================
-- NeoFlow: Neobank Customer Acquisition & Funnel Analytics
-- Author: Shruti
-- Tools: PostgreSQL 16, VSCode
-- ============================================================
-- This project analyzes user acquisition, funnel conversion,
-- and transaction behaviour for a neobank, answering key
-- questions about marketing effectiveness and user engagement.
-- ============================================================


-- ============================================================
-- 1. CAMPAIGN OVERVIEW
-- Understanding our marketing investment across channels
-- ============================================================

-- 1.1 Campaign portfolio summary
SELECT campaign_name, channel, budget, start_date, end_date
FROM campaigns
ORDER BY budget DESC;

-- 1.2 Total marketing spend by channel
SELECT channel, 
    COUNT(*) AS num_campaigns,
    SUM(budget) AS total_budget
FROM campaigns
GROUP BY channel
ORDER BY total_budget DESC;


-- ============================================================
-- 2. USER ACQUISITION ANALYSIS
-- Who are our users and where do they come from?
-- ============================================================

-- 2.1 User signups by country
SELECT country, COUNT(*) AS user_count
FROM users
GROUP BY country
ORDER BY user_count DESC;

-- 2.2 User signups by device type
SELECT device, COUNT(*) AS user_count
FROM users
GROUP BY device;

-- 2.3 Users acquired per marketing channel
SELECT campaigns.channel, COUNT(*) AS user_count
FROM users
INNER JOIN campaigns ON users.campaign_id = campaigns.campaign_id
GROUP BY campaigns.channel
ORDER BY user_count DESC;

-- 2.4 Monthly signup trends
SELECT 
    DATE_TRUNC('month', signup_date)::DATE AS signup_month,
    COUNT(*) AS signups
FROM users
GROUP BY signup_month
ORDER BY signup_month;

-- 2.5 Device split by country
SELECT country, device, COUNT(*) AS user_count
FROM users
GROUP BY country, device
ORDER BY country, user_count DESC;


-- ============================================================
-- 3. FUNNEL ANALYSIS
-- How do users progress through signup → KYC → deposit → transaction?
-- ============================================================

-- 3.1 Overall funnel counts
SELECT event_type, COUNT(DISTINCT user_id) AS user_count
FROM funnel_events
GROUP BY event_type
ORDER BY user_count DESC;

-- 3.2 Users who signed up but never started KYC (drop-off at first step)
SELECT users.user_id, users.signup_date, users.country, campaigns.channel
FROM users
LEFT JOIN funnel_events ON users.user_id = funnel_events.user_id
INNER JOIN campaigns ON users.campaign_id = campaigns.campaign_id
WHERE funnel_events.event_type IS NULL
ORDER BY users.signup_date DESC;

-- 3.3 Funnel conversion rates by marketing channel
-- Key analysis: which channels produce users who actually complete the funnel?
WITH funnel_counts AS (
    SELECT 
        campaigns.channel,
        COUNT(DISTINCT users.user_id) AS total_users,
        COUNT(DISTINCT CASE WHEN funnel_events.event_type = 'kyc_completed' THEN users.user_id END) AS kyc_completed,
        COUNT(DISTINCT CASE WHEN funnel_events.event_type = 'first_deposit' THEN users.user_id END) AS deposited,
        COUNT(DISTINCT CASE WHEN funnel_events.event_type = 'first_transaction' THEN users.user_id END) AS transacted
    FROM users
    INNER JOIN campaigns ON users.campaign_id = campaigns.campaign_id
    LEFT JOIN funnel_events ON users.user_id = funnel_events.user_id
    GROUP BY campaigns.channel
)
SELECT channel, total_users, kyc_completed, deposited, transacted,
    ROUND(100.0 * kyc_completed / total_users, 1) AS kyc_rate_pct,
    ROUND(100.0 * deposited / total_users, 1) AS deposit_rate_pct,
    ROUND(100.0 * transacted / total_users, 1) AS conversion_rate_pct
FROM funnel_counts
ORDER BY conversion_rate_pct DESC;

-- 3.4 Funnel conversion rates by country
WITH country_funnel AS (
    SELECT 
        users.country,
        COUNT(DISTINCT users.user_id) AS total_users,
        COUNT(DISTINCT CASE WHEN funnel_events.event_type = 'kyc_completed' THEN users.user_id END) AS kyc_completed,
        COUNT(DISTINCT CASE WHEN funnel_events.event_type = 'first_transaction' THEN users.user_id END) AS transacted
    FROM users
    LEFT JOIN funnel_events ON users.user_id = funnel_events.user_id
    GROUP BY users.country
)
SELECT country, total_users, kyc_completed, transacted,
    ROUND(100.0 * kyc_completed / total_users, 1) AS kyc_rate_pct,
    ROUND(100.0 * transacted / total_users, 1) AS conversion_rate_pct
FROM country_funnel
ORDER BY conversion_rate_pct DESC;


-- ============================================================
-- 4. TRANSACTION ANALYSIS
-- Understanding spending behaviour of converted users
-- ============================================================

-- 4.1 Transaction volume and value by type
SELECT transaction_type, 
    COUNT(*) AS transaction_count,
    ROUND(SUM(amount), 2) AS total_amount,
    ROUND(AVG(amount), 2) AS avg_amount
FROM transactions
GROUP BY transaction_type
ORDER BY total_amount DESC;

-- 4.2 Transaction size distribution
SELECT 
    CASE 
        WHEN amount >= 200 THEN 'large (200+)'
        WHEN amount >= 50 THEN 'medium (50-199)'
        ELSE 'small (under 50)'
    END AS size_category,
    COUNT(*) AS transaction_count,
    ROUND(SUM(amount), 2) AS total_value
FROM transactions
GROUP BY size_category
ORDER BY total_value DESC;

-- 4.3 Total revenue by marketing channel
-- Tracing the full path: campaign → user → transaction
SELECT campaigns.channel, 
    COUNT(*) AS transaction_count,
    ROUND(SUM(transactions.amount), 2) AS total_revenue,
    ROUND(AVG(transactions.amount), 2) AS avg_transaction
FROM transactions
INNER JOIN users ON transactions.user_id = users.user_id
INNER JOIN campaigns ON users.campaign_id = campaigns.campaign_id
GROUP BY campaigns.channel
ORDER BY total_revenue DESC;

-- 4.4 Revenue per country
SELECT users.country, 
    COUNT(DISTINCT transactions.user_id) AS transacting_users,
    COUNT(*) AS transaction_count,
    ROUND(SUM(transactions.amount), 2) AS total_revenue,
    ROUND(AVG(transactions.amount), 2) AS avg_transaction
FROM transactions
INNER JOIN users ON transactions.user_id = users.user_id
GROUP BY users.country
ORDER BY total_revenue DESC;


-- ============================================================
-- 5. USER SEGMENTATION & RANKING
-- Identifying high-value users and spending patterns
-- ============================================================

-- 5.1 Top 10 users by total spend
SELECT user_id, 
    COUNT(*) AS transaction_count,
    ROUND(SUM(amount), 2) AS total_spent,
    ROUND(AVG(amount), 2) AS avg_transaction
FROM transactions
GROUP BY user_id
ORDER BY total_spent DESC
LIMIT 10;

-- 5.2 Users spending above average (subquery)
SELECT user_id, 
    ROUND(AVG(amount), 2) AS avg_spending
FROM transactions
GROUP BY user_id
HAVING AVG(amount) > (SELECT AVG(amount) FROM transactions)
ORDER BY avg_spending DESC;

-- 5.3 Above-average spenders using CTE (cleaner approach)
WITH user_avg AS (
    SELECT user_id, ROUND(AVG(amount), 2) AS avg_spending
    FROM transactions
    GROUP BY user_id
)
SELECT * FROM user_avg
WHERE avg_spending > (SELECT AVG(amount) FROM transactions)
ORDER BY avg_spending DESC;

-- 5.4 Rank users by total spend within each country (window function)
WITH user_spending AS (
    SELECT users.user_id, users.country,
        ROUND(SUM(transactions.amount), 2) AS total_spent
    FROM transactions
    INNER JOIN users ON transactions.user_id = users.user_id
    GROUP BY users.user_id, users.country
)
SELECT user_id, country, total_spent,
    RANK() OVER (PARTITION BY country ORDER BY total_spent DESC) AS country_rank
FROM user_spending
ORDER BY country, country_rank
LIMIT 30;

-- 5.5 Running total of transactions per user (window function)
-- Showing spending trajectory for a sample user
SELECT user_id, transaction_date, amount,
    SUM(amount) OVER (PARTITION BY user_id ORDER BY transaction_date) AS running_total
FROM transactions
WHERE user_id = 7
ORDER BY transaction_date;


-- ============================================================
-- 6. CHANNEL EFFICIENCY ANALYSIS
-- Which channels deliver the best return on investment?
-- ============================================================

-- 6.1 Conversion rate vs user volume by channel
-- Channels with more than 50 users
SELECT campaigns.channel, COUNT(*) AS user_count
FROM users
INNER JOIN campaigns ON users.campaign_id = campaigns.campaign_id
GROUP BY campaigns.channel
HAVING COUNT(*) > 50
ORDER BY user_count DESC;

-- 6.2 Country-level conversion: total users vs transacting users
WITH total AS (
    SELECT country, COUNT(*) AS total_users
    FROM users
    GROUP BY country
),
transacting AS (
    SELECT users.country, COUNT(DISTINCT transactions.user_id) AS transacting_users
    FROM users
    INNER JOIN transactions ON users.user_id = transactions.user_id
    GROUP BY users.country
)
SELECT total.country, 
    total.total_users, 
    transacting.transacting_users,
    ROUND(100.0 * transacting.transacting_users / total.total_users, 1) AS conversion_rate_pct
FROM total
INNER JOIN transacting ON total.country = transacting.country
ORDER BY conversion_rate_pct DESC;

-- 6.3 Users who never transacted — by channel
-- Identifying where we lose users after acquisition
SELECT campaigns.channel, COUNT(*) AS non_transacting_users
FROM users
LEFT JOIN transactions ON users.user_id = transactions.user_id
INNER JOIN campaigns ON users.campaign_id = campaigns.campaign_id
WHERE transactions.transaction_id IS NULL
GROUP BY campaigns.channel
ORDER BY non_transacting_users DESC;
