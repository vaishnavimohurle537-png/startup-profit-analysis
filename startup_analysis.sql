-- Project: 50 Startups Profit Analysis
-- Objective: To find which spending is most related to profit



USE project_profit_analysis;

-- 1. Data
SELECT * FROM startup LIMIT 5;
SELECT COUNT(*) AS total_rows FROM startup;

-- 2. Missing values
SELECT COUNT(*) - COUNT(RD_Spend) AS rd_nulls,
       COUNT(*) - COUNT(Administration) AS admin_nulls,
       COUNT(*) - COUNT(Marketing_Spend) AS marketing_nulls,
       COUNT(*) - COUNT(State) AS state_nulls,
       COUNT(*) - COUNT(Profit) AS profit_nulls
       
FROM startup;

-- 3. Zero values
SELECT SUM(RD_Spend = 0) AS zero_rd,
       SUM(Marketing_Spend = 0) AS zero_marketing
FROM startup;


-- 4. Duplicate rows
SELECT RD_Spend, Administration, Marketing_Spend, State, Profit,
       COUNT(*) AS copies
FROM startup
GROUP BY RD_Spend, Administration, Marketing_Spend, State, Profit
HAVING COUNT(*) > 1;


-- 5. Summary
SELECT MIN(Profit) AS min_profit, MAX(Profit) AS max_profit,
       ROUND(AVG(Profit),2) AS avg_profit
FROM startup;

-- 6. State wise
SELECT State, COUNT(*) AS startups,
       ROUND(AVG(Profit),2) AS avg_profit
FROM startup
GROUP BY State
ORDER BY avg_profit DESC;

-- 7. Top 5 and Bottom 5
SELECT * FROM startup ORDER BY Profit DESC LIMIT 5;
SELECT * FROM startup ORDER BY Profit ASC LIMIT 5;

-- 8. R&D category
SELECT CASE WHEN RD_Spend < 50000 THEN 'Low'
            WHEN RD_Spend < 100000 THEN 'Medium'
            ELSE 'High' END AS rd_category,
       COUNT(*) AS startups,
       ROUND(AVG(Profit),2) AS avg_profit
FROM startup
GROUP BY rd_category
ORDER BY avg_profit DESC;

-- 9. Above average profit
SELECT * FROM startup
WHERE Profit > (SELECT AVG(Profit) FROM startup)
ORDER BY Profit DESC;

-- 10. Top 3 in each state
WITH ranked AS (
    SELECT State, RD_Spend, Profit,
           RANK() OVER (PARTITION BY State ORDER BY Profit DESC) AS rnk
    FROM startup
)
SELECT * FROM ranked WHERE rnk <= 3 ORDER BY State, rnk;

-- 11. Correlation of R&D with Profit
SELECT ROUND((AVG(RD_Spend*Profit) - AVG(RD_Spend)*AVG(Profit))
       / (STDDEV_POP(RD_Spend)*STDDEV_POP(Profit)), 3) AS corr_rd
FROM startup;

-- 12. Correlation of Marketing and Administration with Profit
SELECT
 ROUND((AVG(Marketing_Spend*Profit) - AVG(Marketing_Spend)*AVG(Profit))
       / (STDDEV_POP(Marketing_Spend)*STDDEV_POP(Profit)), 3) AS corr_marketing,
 ROUND((AVG(Administration*Profit) - AVG(Administration)*AVG(Profit))
       / (STDDEV_POP(Administration)*STDDEV_POP(Profit)), 3) AS corr_admin
FROM startup;

-- 13. Linear regression
WITH s AS (
    SELECT AVG(RD_Spend) AS mx, AVG(Profit) AS my,
           (AVG(RD_Spend*Profit) - AVG(RD_Spend)*AVG(Profit))
           / VAR_POP(RD_Spend) AS slope
    FROM startup
)
SELECT ROUND(slope,4) AS slope, ROUND(my - slope*mx,2) AS intercept FROM s;