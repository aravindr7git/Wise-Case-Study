CREATE OR REPLACE VIEW vw_daily_funnel_stats AS

SELECT
    dt                                                          AS date,
    region,
    platform,
    experience,

    -- Volume
    COUNT(DISTINCT user_id)                                     AS distinct_users,
    COUNT(DISTINCT CASE WHEN event_name = 'Transfer Created'
                        THEN user_id END)                       AS created_users,
    COUNT(DISTINCT CASE WHEN event_name = 'Transfer Funded'
                        THEN user_id END)                       AS funded_users,
    COUNT(DISTINCT CASE WHEN event_name = 'Transfer Transferred'
                        THEN user_id END)                       AS transferred_users,

    -- Conversion Rates
    ROUND(100.0 *
        COUNT(DISTINCT CASE WHEN event_name = 'Transfer Funded'
                            THEN user_id END)
        / NULLIF(COUNT(DISTINCT CASE WHEN event_name = 'Transfer Created'
                                     THEN user_id END), 0), 2) AS cf_cvr_pct,

    ROUND(100.0 *
        COUNT(DISTINCT CASE WHEN event_name = 'Transfer Transferred'
                            THEN user_id END)
        / NULLIF(COUNT(DISTINCT CASE WHEN event_name = 'Transfer Funded'
                                     THEN user_id END), 0), 2) AS ft_cvr_pct,

    ROUND(100.0 *
        COUNT(DISTINCT CASE WHEN event_name = 'Transfer Transferred'
                            THEN user_id END)
        / NULLIF(COUNT(DISTINCT user_id), 0), 2)               AS overall_cvr_pct

FROM
    FunnelEvent_RawData

GROUP BY
    dt,
    region,
    platform,
    experience;
