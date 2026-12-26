
/*
===============================================================================
                    MARKETING PERFORMANCE REPORT
===============================================================================

Purpose:
    Evaluate marketing performance across channels and campaigns:
    revenue, spend, efficiency, wasted budget, engagement, and trends.

Data:
    Table: dbo.marketing_dashboard_data
    Rows: 3,000
    Columns: 30
    Period: 2025-07-31 to 2026-07-31

Important Business Notes:
    - 2025 is a partial year.
    - July 2025 contains only one day.
    - Email and SEO have zero spend and are treated as organic channels.
    - ROAS is calculated from total revenue / total spend.
    - Paid ROAS here uses rows where spend > 0.
    - Revenue with zero spend is not automatically classified as organic
      without source or attribution data.

===============================================================================
*/


-- 1. Preview the dataset

SELECT *
FROM dbo.marketing_dashboard_data;
GO

/*
===============================================================================
1. OVERALL BUSINESS KPIs
===============================================================================
*/

CREATE OR ALTER VIEW dbo.vw_marketing_kpi AS

SELECT
    'Total_Revenue' AS measure_name,
    CAST(SUM(m.revenue) AS DECIMAL(18,2)) AS measure_value
FROM dbo.marketing_dashboard_data m

UNION ALL

SELECT
    'Total_Impressions',
    CAST(SUM(m.impressions) AS DECIMAL(18,2))
FROM dbo.marketing_dashboard_data m

UNION ALL

SELECT
    'Total_Clicks',
    CAST(SUM(m.clicks) AS DECIMAL(18,2))
FROM dbo.marketing_dashboard_data m

UNION ALL

SELECT
    'Total_Conversions',
    CAST(SUM(m.conversions) AS DECIMAL(18,2))
FROM dbo.marketing_dashboard_data m

UNION ALL

SELECT
    'Total_Spend',
    CAST(SUM(m.spend) AS DECIMAL(18,2))
FROM dbo.marketing_dashboard_data m

UNION ALL

-- Overall ROAS including all recorded revenue
SELECT
    'Total_ROAS_Incl_All_Revenue',
    CAST(
        SUM(m.revenue) * 1.0 /
        NULLIF(SUM(m.spend), 0)
        AS DECIMAL(18,2)
    )
FROM dbo.marketing_dashboard_data m

UNION ALL

-- ROAS calculated using rows with positive spend only
SELECT
    'Paid_ROAS',
    CAST(
        SUM(m.revenue) * 1.0 /
        NULLIF(SUM(m.spend), 0)
        AS DECIMAL(18,2)
    )
FROM dbo.marketing_dashboard_data m
WHERE m.spend > 0;

GO

SELECT *
FROM dbo.vw_marketing_kpi;


/*
===============================================================================
2. CHANNEL PERFORMANCE
===============================================================================
*/

-- Which channels generate the highest ROAS?

SELECT
    m.channel,

    ROUND(
        SUM(m.revenue) * 1.0 /
        NULLIF(SUM(m.spend), 0),
        2
    ) AS ROAS

FROM dbo.marketing_dashboard_data m
WHERE m.spend > 0

GROUP BY m.channel
ORDER BY ROAS DESC;


-- Which channels turn impressions into clicks and conversions efficiently?

SELECT
    m.channel,

    ROUND(
        SUM(m.clicks) * 1.0 /
        NULLIF(SUM(m.impressions), 0),
        4
    ) AS CTR,

    ROUND(
        SUM(m.spend) * 1.0 /
        NULLIF(SUM(m.clicks), 0),
        2
    ) AS CPC,

    ROUND(
        SUM(m.spend) * 1.0 /
        NULLIF(SUM(m.conversions), 0),
        2
    ) AS Cost_Per_Conversion,

    ROUND(
        SUM(m.conversions) * 1.0 /
        NULLIF(SUM(m.clicks), 0),
        4
    ) AS Conversion_Rate

FROM dbo.marketing_dashboard_data m
WHERE m.spend > 0

GROUP BY m.channel
ORDER BY CTR DESC;


-- Which channels bring the most engaged visitors?
-- Weighted Engagement vs. Simple Average

SELECT
    m.channel,

    ROUND(
        SUM(m.engagement_score * m.clicks) * 1.0 /
        NULLIF(SUM(m.clicks), 0),
        2
    ) AS Weighted_Engagement,

    ROUND(
        AVG(m.engagement_score),
        2
    ) AS Average_Engagement

FROM dbo.marketing_dashboard_data m

GROUP BY m.channel
ORDER BY Weighted_Engagement DESC;


/*
===============================================================================
3. ROAS CATEGORY ANALYSIS
===============================================================================
*/

-- How much spend and revenue sit in each ROAS category?

SELECT
    m.roas_category,

    ROUND(
        SUM(m.revenue) * 1.0 /
        NULLIF(SUM(m.spend), 0),
        2
    ) AS Overall_ROAS,

    SUM(m.spend) AS Total_Spend,

    SUM(m.revenue) AS Total_Revenue,

    COUNT(*) AS Total_Rows

FROM dbo.marketing_dashboard_data m

GROUP BY m.roas_category
ORDER BY Total_Spend DESC;


/*
===============================================================================
4. WASTED SPEND ANALYSIS
===============================================================================
*/

-- How much budget was spent with zero revenue per channel?

SELECT
    m.channel,

    SUM(m.spend) AS Spend_With_Zero_Revenue,

    COUNT(DISTINCT m.campaign) AS Total_Campaigns,

    COUNT(*) AS Total_Rows

FROM dbo.marketing_dashboard_data m

WHERE m.spend > 0
  AND m.revenue = 0

GROUP BY m.channel
ORDER BY Spend_With_Zero_Revenue DESC;


-- Which campaigns spent money but generated no revenue?

SELECT
    m.channel,
    m.campaign,

    SUM(m.spend) AS Spend_With_Zero_Revenue,

    COUNT(*) AS Total_Rows

FROM dbo.marketing_dashboard_data m

WHERE m.spend > 0
  AND m.revenue = 0

GROUP BY
    m.channel,
    m.campaign

ORDER BY Spend_With_Zero_Revenue DESC;


-- Validate total spend associated with zero-revenue rows

SELECT
    SUM(m.spend) AS Total_Spend_With_Zero_Revenue,

    COUNT(*) AS Total_Rows

FROM dbo.marketing_dashboard_data m

WHERE m.spend > 0
  AND m.revenue = 0;


/*
===============================================================================
5. TIME-BASED PERFORMANCE ANALYSIS
===============================================================================
*/

-- How have revenue, spend, and paid ROAS changed over the years?

SELECT
    m.year AS Report_Year,

    ROUND(
        SUM(m.revenue),
        2
    ) AS Total_Revenue,

    ROUND(
        SUM(m.spend),
        2
    ) AS Total_Spend,

    ROUND(
        SUM(
            CASE
                WHEN m.spend > 0 THEN m.revenue
                ELSE 0
            END
        ) * 1.0
        /
        NULLIF(
            SUM(
                CASE
                    WHEN m.spend > 0 THEN m.spend
                    ELSE 0
                END
            ),
            0
        ),
        2
    ) AS Paid_ROAS

FROM dbo.marketing_dashboard_data m

WHERE m.date IS NOT NULL

GROUP BY m.year
ORDER BY m.year;


-- How do revenue, spend, and paid ROAS move month by month per channel?

SELECT
    m.channel,
    m.year,
    m.month,
    m.month_num,

    ROUND(
        SUM(m.revenue),
        2
    ) AS Total_Revenue,

    ROUND(
        SUM(m.spend),
        2
    ) AS Total_Spend,

    ROUND(
        SUM(
            CASE
                WHEN m.spend > 0 THEN m.revenue
                ELSE 0
            END
        ) * 1.0
        /
        NULLIF(
            SUM(
                CASE
                    WHEN m.spend > 0 THEN m.spend
                    ELSE 0
                END
            ),
            0
        ),
        2
    ) AS Paid_ROAS

FROM dbo.marketing_dashboard_data m

WHERE m.date IS NOT NULL

GROUP BY
    m.channel,
    m.year,
    m.month,
    m.month_num

ORDER BY
    m.year,
    m.month_num,
    m.channel;


/*
===============================================================================
6. CAMPAIGN PERFORMANCE ANALYSIS
===============================================================================
*/

-- Which campaign generates the highest revenue within each channel?

WITH Campaign_Summary AS
(
    SELECT
        m.channel,
        m.campaign,

        SUM(m.revenue) AS Total_Revenue,

        SUM(m.spend) AS Total_Spend

    FROM dbo.marketing_dashboard_data m

    GROUP BY
        m.channel,
        m.campaign
)

SELECT
    *,

    DENSE_RANK() OVER(
        PARTITION BY channel
        ORDER BY Total_Revenue DESC
    ) AS Campaign_Rank

FROM Campaign_Summary

ORDER BY
    channel,
    Campaign_Rank;


-- Which campaigns generate the highest ROAS?
WITH Campaign_Summary AS
(
    SELECT
        m.channel,
        m.campaign,

        SUM(m.revenue) AS Total_Revenue,

        SUM(m.spend) AS Total_Spend

    FROM dbo.marketing_dashboard_data m

    WHERE m.spend > 0

    GROUP BY
        m.channel,
        m.campaign
)

SELECT
    *,

    ROUND(
        Total_Revenue * 1.0 /
        NULLIF(Total_Spend, 0),
        2
    ) AS ROAS,

    DENSE_RANK() OVER(
        ORDER BY
            Total_Revenue * 1.0 /
            NULLIF(Total_Spend, 0) DESC
    ) AS ROAS_Rank

FROM Campaign_Summary

ORDER BY ROAS_Rank;

-- What percentage of total revenue does each campaign contribute?

WITH Campaign_Summary AS
(
    SELECT
        m.campaign,

        SUM(m.revenue) AS Total_Revenue,

        SUM(m.spend) AS Total_Spend

    FROM dbo.marketing_dashboard_data m

    GROUP BY m.campaign
)

SELECT
    *,

    ROUND(
        Total_Revenue * 100.0 /
        NULLIF(
            SUM(Total_Revenue) OVER(),
            0
        ),
        2
    ) AS Revenue_Contribution_Percentage

FROM Campaign_Summary

ORDER BY Revenue_Contribution_Percentage DESC;
/*
===============================================================================
                         END OF REPORT
===============================================================================
*/