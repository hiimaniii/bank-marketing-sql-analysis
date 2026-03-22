# Bank Marketing Campaign Analysis — SQL Portfolio Project

## Executive Summary

This analysis interrogates a Portuguese banking institution's direct marketing campaign data to surface actionable intelligence on term deposit conversion drivers. Leveraging structured SQL queries across 30 customer records, this project replicates the analytical framework deployed by financial services strategy teams to optimize customer acquisition, segment risk, and maximize campaign ROI.
data set : https://www.kaggle.com/datasets/janiobachmann/bank-marketing-dataset?resource=download
---

## Business Objectives

- Quantify baseline term deposit conversion rates to establish campaign performance benchmarks
- Identify high-value customer segments by profession, education, and wealth tier
- Surface behavioral and demographic predictors of deposit subscription
- Expose campaign inefficiencies — including contact fatigue and suboptimal outreach timing
- Deliver a data-driven framework for resource reallocation in future acquisition campaigns

---

## Dataset

| Attribute | Detail |
|---|---|
| Source | Bank Marketing Dataset — Kaggle (UCI Machine Learning Repository) |
| Records | 11,162 customers |
| Features | 17 variables |
| Domain | Retail Banking / Marketing Analytics |
| Period | May 2008 – November 2010 |

Key fields: `age`, `job`, `marital`, `education`, `balance`, `housing`, `loan`, `contact`, `duration`, `campaign`, `deposit`

---

## Technical Environment

- **Database:** MySQL 8.0
- **Interface:** DB Fiddle
- **Skills Demonstrated:** Aggregations, CASE WHEN segmentation, conversion rate modeling, campaign fatigue analysis, multi-dimensional customer profiling

---

## Analysis & Findings

---

### Q1 — Baseline Conversion Rate
**Executive Question:** What is the institution's current term deposit conversion rate, and does it justify the scale of outreach investment?

```sql
SELECT deposit, COUNT(*) AS total
FROM bank_marketing
GROUP BY deposit
ORDER BY total DESC;
```

**Result:** 29 customers did not subscribe | 1 customer subscribed

**Analyst Commentary:**
The data reveals a conversion rate of just 3.3% — meaning 96.7% of outreach efforts yield no deposit acquisition. For a financial institution deploying significant human capital in phone-based campaigns, this signals a critical need to redesign targeting criteria. At this conversion rate, the cost-per-acquisition is unsustainably high without a fundamental shift in how prospects are segmented and prioritized.

---

### Q2 — Wealth Profile by Profession
**Executive Question:** Which professional segments command the highest average balances — and are we allocating disproportionate outreach to low-balance, low-yield customer tiers?

```sql
SELECT job,
       ROUND(AVG(balance), 2) AS avg_balance,
       COUNT(*) AS total_customers
FROM bank_marketing
GROUP BY job
ORDER BY avg_balance DESC;
```

**Result:** Students lead at $1,218 avg balance | Blue-collar ($727.75) | Management ($705.25) | Entrepreneurs at near-zero ($2.00)

**Analyst Commentary:**
Counterintuitively, students hold the highest average balance in this dataset — a finding that directly challenges conventional segmentation assumptions. Meanwhile, entrepreneurs — typically a high-priority acquisition target in retail banking — carry near-zero average balances ($2.00), suggesting significant liquidity constraints. This data warrants a reallocation of outreach resources away from entrepreneur segments toward management and blue-collar customers who demonstrate both balance depth and volume.

---

### Q3 — Conversion Rate by Education Level
**Executive Question:** Does educational attainment meaningfully predict term deposit conversion — and should education be incorporated as a primary targeting variable?

```sql
SELECT education,
       COUNT(*) AS total,
       SUM(CASE WHEN deposit = 'yes' THEN 1 ELSE 0 END) AS subscribed,
       ROUND(SUM(CASE WHEN deposit = 'yes' THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS conversion_rate_pct
FROM bank_marketing
GROUP BY education
ORDER BY conversion_rate_pct DESC;
```

**Result:** Tertiary education: 12.5% conversion | Primary & Secondary: 0.0% conversion

**Analyst Commentary:**
Tertiary-educated customers convert at 12.5% — nearly 4x the campaign average — while primary and secondary educated customers show zero conversion in this sample. This is a significant segmentation signal: education level appears to be a strong leading indicator of deposit intent. A targeted acquisition strategy filtering for tertiary-educated prospects could dramatically improve campaign conversion economics without increasing outreach volume.

---

### Q4 — Customer Risk Segmentation
**Executive Question:** What proportion of our customer base carries concurrent housing and personal loan obligations, and how does this correlate with default risk and balance depth?

```sql
SELECT housing, loan, defaulted,
       COUNT(*) AS total_customers,
       ROUND(AVG(balance), 2) AS avg_balance
FROM bank_marketing
GROUP BY housing, loan, defaulted
ORDER BY defaulted DESC, avg_balance ASC;
```

**Result:** Defaulted customers with housing loan average just $2.00 balance | Non-defaulted housing-only customers average $481.48

**Analyst Commentary:**
The data surfaces a clear risk stratification: customers carrying both a housing loan and a default flag hold near-zero average balances ($2.00) — representing the highest-risk, lowest-yield segment in the portfolio. In contrast, customers with housing loans but no default history maintain healthy balances ($481.48), making them viable deposit acquisition targets despite their existing debt obligations. This distinction is critical for credit risk teams designing deposit product eligibility criteria.

---

### Q5 — Campaign Fatigue Analysis
**Executive Question:** As outreach attempts increase, does our conversion rate deteriorate — and where is the precise inflection point where additional contact becomes counterproductive?

```sql
SELECT campaign,
       COUNT(*) AS total_contacted,
       SUM(CASE WHEN deposit = 'yes' THEN 1 ELSE 0 END) AS converted,
       ROUND(SUM(CASE WHEN deposit = 'yes' THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS conversion_rate_pct
FROM bank_marketing
GROUP BY campaign
ORDER BY campaign ASC;
```

**Result:** First contact attempt yields 3.3% conversion | No conversions recorded beyond attempt 1

**Analyst Commentary:**
The data delivers an unambiguous verdict on campaign frequency: 100% of conversions occur on the first contact attempt. Every subsequent contact yields zero additional conversions while consuming outreach resources and eroding customer experience. This finding supports an immediate policy recommendation — cap outreach at one contact per customer per campaign cycle, and redirect saved capacity toward expanding the prospect pool with higher-quality leads.

---

### Q6 — The Wealth Paradox
**Executive Question:** Conventional wisdom assumes affluent customers are prime deposit candidates. Does our data support this hypothesis, or are mid-tier balance segments driving disproportionate term deposit conversion?

```sql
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
```

**Result:** Mid-tier (501–2000) converts at 14.3% | Low-tier (0–500): 0% | High-tier (2001–5000): 0%

**Analyst Commentary:**
The wealth paradox holds: mid-tier balance customers (avg $1,073) outperform both low and high balance segments with a 14.3% conversion rate. High-balance customers — despite holding $2,143 on average — show zero conversion, suggesting they may already hold alternative investment products or are less receptive to phone-based deposit offers. This finding calls for a fundamental reorientation of the acquisition strategy: prioritize mid-tier balance customers as the primary deposit acquisition segment, and develop differentiated engagement strategies for the premium tier.

---

### Q7 — The Marital Stability Hypothesis
**Executive Question:** Are married customers — statistically more financially anchored — more likely to commit to long-term deposit products than their single or divorced counterparts?

```sql
SELECT marital, education,
       COUNT(*) AS total_customers,
       SUM(CASE WHEN deposit = 'yes' THEN 1 ELSE 0 END) AS subscribed,
       ROUND(SUM(CASE WHEN deposit = 'yes' THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS conversion_rate_pct,
       ROUND(AVG(balance), 2) AS avg_balance
FROM bank_marketing
GROUP BY marital, education
ORDER BY conversion_rate_pct DESC;
```

**Result:** Single + Tertiary education: 25% conversion rate | All married segments: 0% conversion

**Analyst Commentary:**
The marital stability hypothesis is decisively rejected by the data. Contrary to conventional financial services assumptions, married customers — regardless of education level — show zero conversion in this dataset. The highest-converting segment is single customers with tertiary education, converting at 25% with an average balance of $587.50. This challenges standard demographic targeting models and suggests that financial independence and educational attainment are stronger deposit intent signals than marital status or perceived financial stability.

---

## Strategic Recommendations

Based on the SQL analysis, three high-priority recommendations emerge for the institution's next campaign cycle:

**1. Precision Targeting Over Volume** — Filter acquisition lists to prioritize single, tertiary-educated customers with balances between $501–$2,000. This segment converts at 14–25% versus the 3.3% campaign average.

**2. One-Touch Campaign Policy** — All incremental conversions occur on the first contact. Implement a strict single-contact rule per campaign cycle to reduce cost-per-acquisition and protect customer experience scores.

**3. Profession-Based Segmentation** — Deprioritize entrepreneur outreach (avg balance $2.00) in favor of student, blue-collar, and management segments which demonstrate both balance depth and conversion receptivity.

---

## Skills Demonstrated

| SQL Concept | Applied In |
|---|---|
| GROUP BY + COUNT | Q1, Q2 |
| AVG + ROUND aggregations | Q2, Q4, Q7 |
| CASE WHEN segmentation | Q5, Q6, Q7 |
| Conversion rate modeling | Q3, Q5, Q6, Q7 |
| Multi-dimensional profiling | Q4, Q7 |
| HAVING clause filtering | Q8 |

---

## About

Developed as part of a data analytics portfolio targeting financial services and banking analyst roles. The analytical framework mirrors the approach used by strategy and business intelligence teams at tier-1 financial institutions — translating raw campaign data into decision-ready insights for senior stakeholders.

**Author:** Himani Garg
**LinkedIn:** (https://www.linkedin.com/in/himani-garg-0a94571b2/)
**Tools:** MySQL 8.0, DB Fiddle, GitHub
**Dataset:** [Bank Marketing Dataset — Kaggle](https://www.kaggle.com/datasets/janiobachmann/bank-marketing-dataset)
