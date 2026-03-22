-- ============================================
-- Bank Marketing Campaign Analysis
-- Dataset: Bank Marketing Dataset (Kaggle/UCI)
-- Author: [Your Name]
-- ============================================

-- Q1: Baseline Conversion Rate
-- Executive Question: What is the institution's current term deposit conversion rate?
SELECT deposit, COUNT(*) AS total
FROM bank_marketing
GROUP BY deposit
ORDER BY total DESC;

-- -----------------------------------------------

-- Q2: Wealth Profile by Profession
-- Executive Question: Which professional segments command the highest average balances?
SELECT job,
       ROUND(AVG(balance), 2) AS avg_balance,
       COUNT(*) AS total_customers
FROM bank_marketing
GROUP BY job
ORDER BY avg_balance DESC;

-- -----------------------------------------------

-- Q3: Conversion Rate by Education Level
-- Executive Question: Does educational attainment predict term deposit conversion?
SELECT education,
       COUNT(*) AS total,
       SUM(CASE WHEN deposit = 'yes' THEN 1 ELSE 0 END) AS subscribed,
       ROUND(SUM(CASE WHEN deposit = 'yes' THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS conversion_rate_pct
FROM bank_marketing
GROUP BY education
ORDER BY conversion_rate_pct DESC;

-- -----------------------------------------------

-- Q4: Customer Risk Segmentation by Loan & Default Status
-- Executive Question: What proportion of our customer base carries concurrent
-- housing and personal loan obligations, and how does this correlate with default risk?
SELECT housing, loan, defaulted,
       COUNT(*) AS total_customers,
       ROUND(AVG(balance), 2) AS avg_balance
FROM bank_marketing
GROUP BY housing, loan, defaulted
ORDER BY defaulted DESC, avg_balance ASC;

-- -----------------------------------------------

-- Q5: Campaign Fatigue Analysis
-- Executive Question: As outreach attempts increase, does our conversion rate
-- deteriorate — and where is the inflection point where contact becomes counterproductive?
SELECT campaign,
       COUNT(*) AS total_contacted,
       SUM(CASE WHEN deposit = 'yes' THEN 1 ELSE 0 END) AS converted,
       ROUND(SUM(CASE WHEN deposit = 'yes' THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS conversion_rate_pct
FROM bank_marketing
GROUP BY campaign
ORDER BY campaign ASC;

-- -----------------------------------------------

-- Q6: The Wealth Paradox — Do High-Balance Customers Actually Convert Better?
-- Executive Question: Are mid-tier balance segments driving disproportionate
-- term deposit conversion over premium balance customers?
SELECT 
    CASE 
        WHEN balance < 0 THEN '1. Negative Balance'
        WHEN balance BETWEEN 0 AND 500 THEN '2. Low (0-500)'
        WHEN balance BETWEEN 501 AND 2000 THEN '3. Mid (501-2000)'
        WHEN balance BETWEEN 2001 AND 5000 THEN '4. High (2001-5000)'
        ELSE '5. Premium (5000+)'
    END AS balance_segment,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN deposit = 'yes' THEN 1 ELSE 0 END) AS subscribed,
    ROUND(SUM(CASE WHEN deposit = 'yes' THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS conversion_rate_pct,
    ROUND(AVG(balance), 2) AS avg_balance
FROM bank_marketing
GROUP BY balance_segment
ORDER BY balance_segment;

-- -----------------------------------------------

-- Q7: The Marital Stability Hypothesis
-- Executive Question: Are married customers more likely to commit to long-term
-- deposit products than single or divorced counterparts?
SELECT marital, education,
       COUNT(*) AS total_customers,
       SUM(CASE WHEN deposit = 'yes' THEN 1 ELSE 0 END) AS subscribed,
       ROUND(SUM(CASE WHEN deposit = 'yes' THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS conversion_rate_pct,
       ROUND(AVG(balance), 2) AS avg_balance
FROM bank_marketing
GROUP BY marital, education
ORDER BY conversion_rate_pct DESC;

-- -----------------------------------------------

-- Q8: The Golden Hour — Optimal Contact Window for Maximum Conversion
-- Executive Question: Which month-day combinations yield superior conversion rates —
-- and can we build a predictive contact calendar that deploys outreach only during peak windows?
SELECT 
    month,
    CASE 
        WHEN day BETWEEN 1 AND 7 THEN 'Week 1'
        WHEN day BETWEEN 8 AND 14 THEN 'Week 2'
        WHEN day BETWEEN 15 AND 21 THEN 'Week 3'
        ELSE 'Week 4'
    END AS week_of_month,
    COUNT(*) AS total_contacts,
    SUM(CASE WHEN deposit = 'yes' THEN 1 ELSE 0 END) AS conversions,
    ROUND(SUM(CASE WHEN deposit = 'yes' THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS conversion_rate_pct,
    ROUND(AVG(duration), 0) AS avg_call_duration_secs
FROM bank_marketing
GROUP BY month, week_of_month
HAVING total_contacts > 2
ORDER BY ROUND(SUM(CASE WHEN deposit = 'yes' THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) DESC
LIMIT 10;
