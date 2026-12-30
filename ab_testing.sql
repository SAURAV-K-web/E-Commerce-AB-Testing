 SELECT current_database(), current_user;


CREATE TABLE ab_testing (
    user_id BIGINT PRIMARY KEY,
    timestamp TIMESTAMP,
    "group" VARCHAR(20),
    landing_page VARCHAR(20),
    converted INTEGER
);


SELECT column_name,
       data_type
FROM information_schema.columns
WHERE table_name = 'ab_testing'
ORDER BY ordinal_position;


SELECT COUNT(*)
FROM ab_testing;

-- Check the number of unique users in the dataset
SELECT COUNT(DISTINCT user_id)
FROM ab_testing;

-- Check duplicate user IDs
SELECT user_id,
       COUNT(*)
FROM ab_testing
GROUP BY user_id
HAVING COUNT(*) > 1;

-- Check NULL values in each important column
SELECT
    COUNT(*) FILTER (WHERE user_id IS NULL) AS null_user_id,
    COUNT(*) FILTER (WHERE timestamp IS NULL) AS null_timestamp,
    COUNT(*) FILTER (WHERE "group" IS NULL) AS null_group,
    COUNT(*) FILTER (WHERE landing_page IS NULL) AS null_landing_page,
    COUNT(*) FILTER (WHERE converted IS NULL) AS null_converted
FROM ab_testing;

--Check A/B testing group distribution
-- Check user distribution by experiment group
SELECT
    "group",
     COUNT(*) AS total_users
FROM ab_testing
GROUP BY "group"
ORDER BY "group";

--Calculate group distribution percentage
-- Calculate percentage of users in each group
SELECT
    "group",
    COUNT(*) AS total_users,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage
FROM ab_testing
GROUP BY "group";


-- Calculate conversion rate for each experiment group
SELECT
    "group",
    COUNT(*) AS total_users,
    SUM(converted) AS converted_users,
    ROUND(
        SUM(converted) * 100.0 / COUNT(*),
        2
    ) AS conversion_rate
FROM ab_testing
GROUP BY "group"
ORDER BY "group";

-- Calculate conversion rate difference between groups
WITH conversion AS (
    SELECT
        "group",
        SUM(converted) * 100.0 / COUNT(*) AS conversion_rate
    FROM ab_testing
    GROUP BY "group"
)
SELECT
    ROUND(
        MAX(conversion_rate) FILTER (WHERE "group" = 'treatment')
        -
        MAX(conversion_rate) FILTER (WHERE "group" = 'control'),
        4
    ) AS conversion_difference
FROM conversion;


--Compare total conversions by group
-- Compare converted and non-converted users by group
SELECT
    "group",
    converted,
    COUNT(*) AS total_users
FROM ab_testing
GROUP BY
    "group",
    converted
ORDER BY
    "group",
    converted;

--Calculate conversion rate by landing page
-- Compare conversion rates by landing page
SELECT
    landing_page,
    COUNT(*) AS total_users,
    SUM(converted) AS converted_users,
    ROUND(
        SUM(converted) * 100.0 / COUNT(*),
        2
    ) AS conversion_rate
FROM ab_testing
GROUP BY landing_page
ORDER BY conversion_rate DESC;


-- Analyze user activity by hour
SELECT
    EXTRACT(HOUR FROM timestamp) AS hour,
    COUNT(*) AS total_users
FROM ab_testing
GROUP BY hour
ORDER BY total_users DESC;



--Daily User Activity
-- Analyze daily user activity
SELECT
    DATE(timestamp) AS activity_date,
    COUNT(*) AS total_users
FROM ab_testing
GROUP BY activity_date
ORDER BY total_users DESC;


--Daily Conversion Rate
--kis date ko conversion rate sabse zyada tha
-- Analyze daily conversion performance
SELECT
    DATE(timestamp) AS activity_date,
    COUNT(*) AS total_users,
    SUM(converted) AS converted_users,
    ROUND(
        SUM(converted) * 100.0 / COUNT(*),
        2
    ) AS conversion_rate
FROM ab_testing
GROUP BY activity_date
ORDER BY conversion_rate DESC;


--Conversion Rate by Landing Page and Group
-- Compare conversion rates by group and landing page
SELECT
    "group",
    landing_page,
    COUNT(*) AS total_users,
    SUM(converted) AS converted_users,
    ROUND(
        SUM(converted) * 100.0 / COUNT(*),
        2
    ) AS conversion_rate
FROM ab_testing
GROUP BY
    "group",
    landing_page
ORDER BY
    "group",
    landing_page;


--Check Landing Page Assignment Accuracy
-- Check incorrect landing page assignments
SELECT
    "group",
    landing_page,
    COUNT(*) AS total_users
FROM ab_testing
WHERE
    ("group" = 'control' AND landing_page != 'old_page')
    OR
    ("group" = 'treatment' AND landing_page != 'new_page')
GROUP BY
    "group",
    landing_page;



--Calculate Overall Conversion Rate
SELECT
    COUNT(*) AS total_users,
    SUM(converted) AS total_converted,
    COUNT(*) - SUM(converted) AS total_not_converted,
    ROUND(
        SUM(converted) * 100.0 / COUNT(*),
        2
    ) AS overall_conversion_rate
FROM ab_testing;


-- Compare conversion rates between Control and Treatment
SELECT
    "group",
    COUNT(*) AS total_users,
    SUM(converted) AS converted_users,
    ROUND(
        AVG(converted) * 100,
        4
    ) AS conversion_rate
FROM ab_testing
GROUP BY "group"
ORDER BY conversion_rate DESC;

--Calculate Relative Conversion Lift (%)
-- Calculate relative conversion lift of Treatment over Control
WITH conversion AS (
    SELECT
        "group",
        AVG(converted) AS conversion_rate
    FROM ab_testing
    GROUP BY "group"
)
SELECT
    ROUND(
        (
            MAX(conversion_rate) FILTER (WHERE "group" = 'treatment')
            -
            MAX(conversion_rate) FILTER (WHERE "group" = 'control')
        )
        /
        MAX(conversion_rate) FILTER (WHERE "group" = 'control')
        * 100,
        2
    ) AS relative_lift_percentage
FROM conversion;





/*calculate:
1. Pooled conversion rate
2. Standard error
3. Z-statistic
4. P-value
5. Final A/B test conclusion
*/


--Calculate successes and total users
SELECT
    "group",
    COUNT(*) AS total_users,
    SUM(converted) AS converted_users,
    AVG(converted) AS conversion_rate
FROM ab_testing
GROUP BY "group";


--Calculate Pooled Conversion Rate
WITH conversion AS (
    SELECT
        "group",
        COUNT(*) AS total_users,
        SUM(converted) AS converted_users
    FROM ab_testing
    GROUP BY "group"
)
SELECT
    SUM(converted_users) AS total_converted,
    SUM(total_users) AS total_users,
    ROUND(
        SUM(converted_users)::NUMERIC /
        SUM(total_users),
        6
    ) AS pooled_conversion_rate
FROM conversion;


--Calculate Standard Error (SE)
WITH conversion AS (
    SELECT
        "group",
        COUNT(*) AS total_users,
        SUM(converted) AS converted_users
    FROM ab_testing
    GROUP BY "group"
),
pooled AS (
    SELECT
        SUM(converted_users)::NUMERIC /
        SUM(total_users) AS pooled_rate,
        MAX(total_users) FILTER (
            WHERE "group" = 'control'
        ) AS n_control,
        MAX(total_users) FILTER (
            WHERE "group" = 'treatment'
        ) AS n_treatment
    FROM conversion
)
SELECT
    pooled_rate,
    n_control,
    n_treatment,
    SQRT(
        pooled_rate * (1 - pooled_rate) *
        (1.0 / n_control + 1.0 / n_treatment)
    ) AS standard_error
FROM pooled;



--Calculate Z-Statistic
WITH conversion AS (
    SELECT
        "group",
        COUNT(*) AS total_users,
        SUM(converted) AS converted_users,
        AVG(converted) AS conversion_rate
    FROM ab_testing
    GROUP BY "group"
),
pooled AS (
    SELECT
        SUM(converted_users)::NUMERIC /
        SUM(total_users) AS pooled_rate,
        MAX(total_users) FILTER (
            WHERE "group" = 'control'
        ) AS n_control,
        MAX(total_users) FILTER (
            WHERE "group" = 'treatment'
        ) AS n_treatment,
        MAX(conversion_rate) FILTER (
            WHERE "group" = 'control'
        ) AS control_rate,
        MAX(conversion_rate) FILTER (
            WHERE "group" = 'treatment'
        ) AS treatment_rate
    FROM conversion
),
test AS (
    SELECT
        *,
        SQRT(
            pooled_rate * (1 - pooled_rate) *
            (1.0 / n_control + 1.0 / n_treatment)
        ) AS standard_error
    FROM pooled
)
SELECT
    control_rate,
    treatment_rate,
    standard_error,
    (treatment_rate - control_rate) /
    standard_error AS z_statistic
FROM test;


--Calculate P-Value
WITH conversion AS (
    SELECT
        "group",
        COUNT(*) AS total_users,
        SUM(converted) AS converted_users,
        AVG(converted) AS conversion_rate
    FROM ab_testing
    GROUP BY "group"
),
pooled AS (
    SELECT
        SUM(converted_users)::NUMERIC /
        SUM(total_users) AS pooled_rate,
        MAX(total_users) FILTER (
            WHERE "group" = 'control'
        ) AS n_control,
        MAX(total_users) FILTER (
            WHERE "group" = 'treatment'
        ) AS n_treatment,
        MAX(conversion_rate) FILTER (
            WHERE "group" = 'control'
        ) AS control_rate,
        MAX(conversion_rate) FILTER (
            WHERE "group" = 'treatment'
        ) AS treatment_rate
    FROM conversion
),
test AS (
    SELECT
        *,
        SQRT(
            pooled_rate * (1 - pooled_rate) *
            (1.0 / n_control + 1.0 / n_treatment)
        ) AS standard_error
    FROM pooled
),
z AS (
    SELECT
        *,
        (treatment_rate - control_rate) /
        standard_error AS z_statistic
    FROM test
)
SELECT
    z_statistic,
    2 * (
        1 - (
            0.5 * (
                1 + SIGN(z_statistic) *
                SQRT(
                    1 - EXP(
                        -2 * z_statistic * z_statistic / PI()
                    )
                )
            )
        )
    ) AS approximate_p_value
FROM z;


--Final A/B Testing Conclusion
WITH conversion AS (
    SELECT
        "group",
        COUNT(*) AS total_users,
        SUM(converted) AS converted_users,
        AVG(converted) AS conversion_rate
    FROM ab_testing
    GROUP BY "group"
),
pooled AS (
    SELECT
        SUM(converted_users)::NUMERIC /
        SUM(total_users) AS pooled_rate,
        MAX(total_users) FILTER (
            WHERE "group" = 'control'
        ) AS n_control,
        MAX(total_users) FILTER (
            WHERE "group" = 'treatment'
        ) AS n_treatment,
        MAX(conversion_rate) FILTER (
            WHERE "group" = 'control'
        ) AS control_rate,
        MAX(conversion_rate) FILTER (
            WHERE "group" = 'treatment'
        ) AS treatment_rate
    FROM conversion
),
test AS (
    SELECT *,
        SQRT(
            pooled_rate * (1 - pooled_rate) *
            (1.0 / n_control + 1.0 / n_treatment)
        ) AS standard_error
    FROM pooled
),
z AS (
    SELECT *,
        (treatment_rate - control_rate) /
        standard_error AS z_statistic
    FROM test
)
SELECT
    ROUND(control_rate * 100, 2) AS control_conversion_pct,
    ROUND(treatment_rate * 100, 2) AS treatment_conversion_pct,
    ROUND((treatment_rate - control_rate) * 100, 4)
        AS absolute_difference_pp,
    ROUND(
        ((treatment_rate - control_rate) / control_rate) * 100,
        2
    ) AS relative_lift_pct,
    ROUND(z_statistic, 4) AS z_statistic,
    CASE
        WHEN ABS(z_statistic) > 1.959964
        THEN 'Reject Null Hypothesis'
        ELSE 'Fail to Reject Null Hypothesis'
    END AS statistical_decision
FROM z;


-----------Business Analysis--------------
--SQL Business Analysis – Group Performance
--Group-wise performance analysis
SELECT
    "group",
    COUNT(*) AS total_users,
    SUM(converted) AS converted_users,
    COUNT(*) - SUM(converted) AS non_converted_users,
    ROUND(AVG(converted)::NUMERIC * 100, 2)
        AS conversion_rate_percentage
FROM ab_testing
GROUP BY "group"
ORDER BY conversion_rate_percentage DESC;


--Time-Based Conversion Analysis
SELECT
    EXTRACT(HOUR FROM "timestamp") AS hour,
    COUNT(*) AS total_users,
    SUM(converted) AS converted_users,
    ROUND(
        AVG(converted)::NUMERIC * 100,
        2
    ) AS conversion_rate_percentage
FROM ab_testing
GROUP BY hour
ORDER BY hour;


--Daily Conversion Trend Analysis
SELECT
    DATE("timestamp") AS analysis_date,
    COUNT(*) AS total_users,
    SUM(converted) AS converted_users,
    COUNT(*) - SUM(converted) AS non_converted_users,
    ROUND(
        AVG(converted)::NUMERIC * 100,
        2
    ) AS conversion_rate_percentage
FROM ab_testing
GROUP BY DATE("timestamp")
ORDER BY analysis_date;


--Control vs Treatment – Daily Conversion Analysis
SELECT
    DATE("timestamp") AS analysis_date,

    "group",

    COUNT(*) AS total_users,

    SUM(converted) AS converted_users,

    ROUND(
        AVG(converted)::NUMERIC * 100,
        2
    ) AS conversion_rate_percentage

FROM ab_testing

GROUP BY
    DATE("timestamp"),
    "group"

ORDER BY
    analysis_date,
    "group";



--Landing Page Performance Analysis
SELECT
    landing_page,
    COUNT(*) AS total_users,
    SUM(converted) AS converted_users,
    COUNT(*) - SUM(converted) AS non_converted_users,
    ROUND(
        AVG(converted)::NUMERIC * 100,
        2
    ) AS conversion_rate_percentage
FROM ab_testing
GROUP BY landing_page
ORDER BY conversion_rate_percentage DESC;


--Landing Page Performance by Date
SELECT
    DATE("timestamp") AS analysis_date,
    landing_page,
    COUNT(*) AS total_users,
    SUM(converted) AS converted_users,
    ROUND(
        AVG(converted)::NUMERIC * 100,
        2
    ) AS conversion_rate_percentage
FROM ab_testing
GROUP BY
    DATE("timestamp"),
    landing_page
ORDER BY
    analysis_date,
    landing_page;


--Conversion Rate by Day of Week
SELECT
    TO_CHAR("timestamp", 'Day') AS day_name,
    EXTRACT(ISODOW FROM "timestamp") AS day_number,
    COUNT(*) AS total_users,
    SUM(converted) AS converted_users,
    ROUND(
        AVG(converted)::NUMERIC * 100,
        2
    ) AS conversion_rate_percentage
FROM ab_testing
GROUP BY
    TO_CHAR("timestamp", 'Day'),
    EXTRACT(ISODOW FROM "timestamp")
ORDER BY day_number;


--Control vs Treatment – Day-wise Conversion Analysis
SELECT
    EXTRACT(ISODOW FROM "timestamp") AS day_number,
    TO_CHAR("timestamp", 'FMDay') AS day_name,
    "group",
    COUNT(*) AS total_users,
    SUM(converted) AS converted_users,
    ROUND(
        AVG(converted)::NUMERIC * 100,
        2
    ) AS conversion_rate_percentage
FROM ab_testing
GROUP BY
    EXTRACT(ISODOW FROM "timestamp"),
    TO_CHAR("timestamp", 'FMDay'),
    "group"
ORDER BY
    day_number,
    "group";


--Conversion Rate by Hour and Experiment Group
SELECT
    EXTRACT(HOUR FROM "timestamp") AS hour,
    "group",
    COUNT(*) AS total_users,
    SUM(converted) AS converted_users,
    ROUND(
        AVG(converted)::NUMERIC * 100,
        2
    ) AS conversion_rate_percentage
FROM ab_testing
GROUP BY
    EXTRACT(HOUR FROM "timestamp"),
    "group"
ORDER BY
    hour,
    "group";


--Conversion Rate by Hour and Day of Week
SELECT
    EXTRACT(ISODOW FROM "timestamp") AS day_number,
    TO_CHAR("timestamp", 'FMDay') AS day_name,
    EXTRACT(HOUR FROM "timestamp") AS hour,
    "group",
    COUNT(*) AS total_users,
    SUM(converted) AS converted_users,
    ROUND(
        AVG(converted)::NUMERIC * 100,
        2
    ) AS conversion_rate_percentage
FROM ab_testing
GROUP BY
    EXTRACT(ISODOW FROM "timestamp"),
    TO_CHAR("timestamp", 'FMDay'),
    EXTRACT(HOUR FROM "timestamp"),
    "group"
ORDER BY
    day_number,
    hour,
    "group";



--Direct Conversion Rate Comparison
WITH conversion AS (
    SELECT
        "group",
        COUNT(*) AS total_users,
        SUM(converted) AS converted_users,
        AVG(converted) AS conversion_rate
    FROM ab_testing
    GROUP BY "group"
)
SELECT
    MAX(total_users) FILTER (
        WHERE "group" = 'control'
    ) AS control_users,

    MAX(total_users) FILTER (
        WHERE "group" = 'treatment'
    ) AS treatment_users,

    ROUND(
        MAX(conversion_rate) FILTER (
            WHERE "group" = 'control'
        ) * 100, 2
    ) AS control_conversion_pct,

    ROUND(
        MAX(conversion_rate) FILTER (
            WHERE "group" = 'treatment'
        ) * 100, 2
    ) AS treatment_conversion_pct,

    ROUND(
        (
            MAX(conversion_rate) FILTER (
                WHERE "group" = 'treatment'
            ) -
            MAX(conversion_rate) FILTER (
                WHERE "group" = 'control'
            )
        ) * 100, 4
    ) AS absolute_difference_pp,

    ROUND(
        (
            MAX(conversion_rate) FILTER (
                WHERE "group" = 'treatment'
            ) -
            MAX(conversion_rate) FILTER (
                WHERE "group" = 'control'
            )
        ) /
        MAX(conversion_rate) FILTER (
            WHERE "group" = 'control'
        ) * 100, 2
    ) AS relative_lift_pct

FROM conversion;





------------------------Export SQL Data for Power BI---------------------