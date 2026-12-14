-- ============================================================================
-- PROJECT 2: INDIAN STOCK MARKET DATA ANALYTICS (09-Dec-2025 to 09-Dec-2026)
-- Database: indian_stock_market
-- ============================================================================

-- TASK 1A. Data Coverage Verification
SELECT 
    index_name,
    MIN(date) AS start_date,
    MAX(date) AS end_date,
    COUNT(*) AS total_trading_days
FROM clean_indices_daily
WHERE index_name = 'Nifty_50'
GROUP BY index_name;

-- TASK 1B. Monthly Returns, Best/Worst Month Ranking, Corrections & Trend Regimes
WITH MonthlyAgg AS (
    SELECT 
        TO_CHAR(date, 'YYYY-MM') AS year_month,
        MIN(close) AS month_low_close,
        MAX(cumulative_peak) AS running_peak,
        MIN(drawdown_pct) AS max_drawdown_pct,
        AVG(close) AS avg_close,
        AVG(sma_50) AS avg_sma_50,
        AVG(sma_200) AS avg_sma_200
    FROM clean_indices_daily
    WHERE index_name = 'Nifty_50'
    GROUP BY TO_CHAR(date, 'YYYY-MM')
),
MonthEndPrices AS (
    SELECT 
        TO_CHAR(date, 'YYYY-MM') AS year_month,
        close AS month_end_close,
        ROW_NUMBER() OVER (PARTITION BY TO_CHAR(date, 'YYYY-MM') ORDER BY date DESC) AS rn
    FROM clean_indices_daily
    WHERE index_name = 'Nifty_50'
),
CombinedMonthly AS (
    SELECT 
        a.year_month,
        e.month_end_close,
        ((e.month_end_close - LAG(e.month_end_close) OVER (ORDER BY a.year_month)) 
          / LAG(e.month_end_close) OVER (ORDER BY a.year_month)) * 100 AS monthly_return_pct,
        a.max_drawdown_pct,
        a.avg_close,
        a.avg_sma_50,
        a.avg_sma_200
    FROM MonthlyAgg a
    JOIN MonthEndPrices e ON a.year_month = e.year_month AND e.rn = 1
)
SELECT 
    year_month,
    ROUND(month_end_close::NUMERIC, 2) AS month_end_close,
    ROUND(monthly_return_pct::NUMERIC, 2) AS monthly_return_pct,
    CASE 
        WHEN monthly_return_pct = MAX(monthly_return_pct) OVER () THEN 'Best Performing Month'
        WHEN monthly_return_pct = MIN(monthly_return_pct) OVER () THEN 'Worst Performing Month'
        WHEN monthly_return_pct > 0 THEN 'Positive Month'
        WHEN monthly_return_pct < 0 THEN 'Negative Month'
        ELSE 'Base Period'
    END AS monthly_performance_label,
    ROUND(max_drawdown_pct::NUMERIC, 2) AS peak_to_trough_drawdown_pct,
    CASE 
        WHEN max_drawdown_pct <= -10.0 THEN 'Major Correction (>=10%)'
        WHEN max_drawdown_pct <= -5.0 THEN 'Moderate Pullback (5%-10%)'
        ELSE 'Normal Range (<5%)'
    END AS correction_status,
    ROUND(avg_sma_50::NUMERIC, 2) AS avg_sma_50,
    ROUND(avg_sma_200::NUMERIC, 2) AS avg_sma_200,
    CASE 
        WHEN avg_sma_200 IS NULL THEN 'Warmup (<200D)'
        WHEN avg_close > avg_sma_50 AND avg_sma_50 > avg_sma_200 THEN 'Bullish Uptrend'
        WHEN avg_close < avg_sma_50 AND avg_sma_50 < avg_sma_200 THEN 'Bearish Downtrend'
        ELSE 'Recovery / Transition'
    END AS market_trend_regime
FROM CombinedMonthly
ORDER BY year_month;


-- TASK 2: SECTOR-WISE ANALYSIS
WITH Bounds AS (
    SELECT DISTINCT
        index_name,
        FIRST_VALUE(close) OVER (PARTITION BY index_name ORDER BY date ASC) AS start_close,
        FIRST_VALUE(close) OVER (PARTITION BY index_name ORDER BY date DESC) AS end_close
    FROM clean_indices_daily
),
RiskMetrics AS (
    SELECT 
        index_name,
        STDDEV_SAMP(daily_return_pct) * SQRT(252) AS annualized_vol_pct,
        MIN(drawdown_pct) AS max_drawdown_pct
    FROM clean_indices_daily
    GROUP BY index_name
),
SectorPerf AS (
    SELECT 
        b.index_name,
        b.start_close,
        b.end_close,
        ((b.end_close - b.start_close) / b.start_close) * 100 AS return_1yr_pct,
        r.annualized_vol_pct,
        r.max_drawdown_pct
    FROM Bounds b
    JOIN RiskMetrics r ON b.index_name = r.index_name
)
SELECT 
    s.index_name AS sector_or_benchmark,
    ROUND(s.start_close::NUMERIC, 2) AS start_close,
    ROUND(s.end_close::NUMERIC, 2) AS end_close,
    ROUND(s.return_1yr_pct::NUMERIC, 2) AS return_1yr_pct,
    ROUND((s.return_1yr_pct - n.return_1yr_pct)::NUMERIC, 2) AS alpha_vs_nifty50_pct,
    ROUND(s.annualized_vol_pct::NUMERIC, 2) AS annualized_vol_pct,
    ROUND(s.max_drawdown_pct::NUMERIC, 2) AS max_drawdown_pct,
    ROUND((s.return_1yr_pct / NULLIF(s.annualized_vol_pct, 0))::NUMERIC, 2) AS return_to_vol_ratio,
    CASE 
        WHEN s.index_name = 'Nifty_50' THEN 'Benchmark Index'
        WHEN s.return_1yr_pct = MAX(CASE WHEN s.index_name <> 'Nifty_50' THEN s.return_1yr_pct END) OVER () THEN 'Best Performing Sector'
        WHEN s.return_1yr_pct = MIN(CASE WHEN s.index_name <> 'Nifty_50' THEN s.return_1yr_pct END) OVER () THEN 'Worst Performing Sector'
        WHEN s.return_1yr_pct > n.return_1yr_pct THEN 'Outperformed Benchmark'
        ELSE 'Underperformed Benchmark'
    END AS sector_classification
FROM SectorPerf s
CROSS JOIN (SELECT return_1yr_pct FROM SectorPerf WHERE index_name = 'Nifty_50') n
ORDER BY s.return_1yr_pct DESC;


-- TASK 3A: VOLATILITY & SIGNIFICANT DAILY MOVEMENT FREQUENCY
SELECT 
    index_name,
    COUNT(daily_return_pct) AS trading_days,
    ROUND(STDDEV_SAMP(daily_return_pct)::NUMERIC, 3) AS daily_std_pct,
    ROUND((STDDEV_SAMP(daily_return_pct) * SQRT(252))::NUMERIC, 2) AS annualized_vol_pct,
    ROUND(MAX(daily_return_pct)::NUMERIC, 2) AS max_single_day_gain_pct,
    ROUND(MIN(daily_return_pct)::NUMERIC, 2) AS max_single_day_loss_pct,
    SUM(CASE WHEN ABS(daily_return_pct) > 1.0 THEN 1 ELSE 0 END) AS days_move_gt_1pct,
    SUM(CASE WHEN ABS(daily_return_pct) > 1.5 THEN 1 ELSE 0 END) AS days_move_gt_1_5pct,
    SUM(CASE WHEN ABS(daily_return_pct) > 2.0 THEN 1 ELSE 0 END) AS days_move_gt_2pct,
    ROUND((SUM(CASE WHEN ABS(daily_return_pct) > 1.5 THEN 1 ELSE 0 END)::NUMERIC / COUNT(daily_return_pct)) * 100, 1) AS pct_days_gt_1_5pct
FROM clean_indices_daily
WHERE index_name IN ('Nifty_50', 'Bank_Nifty')
GROUP BY index_name;


-- TASK 3B: HIGH & LOW VOLATILITY PERIODS BY MONTH
WITH MonthlyVol AS (
    SELECT 
        index_name,
        TO_CHAR(date, 'YYYY-MM') AS year_month,
        STDDEV_SAMP(daily_return_pct) * SQRT(252) AS annualized_vol_pct,
        MAX(ABS(daily_return_pct)) AS peak_daily_swing_pct
    FROM clean_indices_daily
    WHERE index_name IN ('Nifty_50', 'Bank_Nifty')
      AND daily_return_pct IS NOT NULL
    GROUP BY index_name, TO_CHAR(date, 'YYYY-MM')
)
SELECT 
    index_name,
    year_month,
    ROUND(annualized_vol_pct::NUMERIC, 2) AS annualized_vol_pct,
    ROUND(peak_daily_swing_pct::NUMERIC, 2) AS peak_daily_swing_pct,
    CASE 
        WHEN annualized_vol_pct >= 20.0 THEN 'High Volatility Period'
        WHEN annualized_vol_pct <= 12.0 THEN 'Low Volatility Period'
        ELSE 'Moderate Volatility Period'
    END AS volatility_regime
FROM MonthlyVol
ORDER BY index_name, year_month;


-- TASK 4: STOCK PERFORMANCE ANALYSIS (ALL 50 NIFTY CONSTITUENTS)
WITH NiftyOverall AS (
    SELECT DISTINCT
        ((FIRST_VALUE(close) OVER (ORDER BY date DESC) - FIRST_VALUE(close) OVER (ORDER BY date ASC)) 
          / FIRST_VALUE(close) OVER (ORDER BY date ASC)) * 100 AS nifty_1yr_pct
    FROM clean_indices_daily
    WHERE index_name = 'Nifty_50'
),
NiftyMonthly AS (
    SELECT 
        year_month,
        (close - LAG(close) OVER (ORDER BY year_month)) / LAG(close) OVER (ORDER BY year_month) AS nifty_m_ret
    FROM (
        SELECT TO_CHAR(date, 'YYYY-MM') AS year_month, close,
               ROW_NUMBER() OVER (PARTITION BY TO_CHAR(date, 'YYYY-MM') ORDER BY date DESC) AS rn
        FROM clean_indices_daily WHERE index_name = 'Nifty_50'
    ) t WHERE rn = 1
),
StockMonthly AS (
    SELECT 
        ticker,
        year_month,
        (close - LAG(close) OVER (PARTITION BY ticker ORDER BY year_month)) / LAG(close) OVER (PARTITION BY ticker ORDER BY year_month) AS stock_m_ret
    FROM (
        SELECT ticker, TO_CHAR(date, 'YYYY-MM') AS year_month, close,
               ROW_NUMBER() OVER (PARTITION BY ticker, TO_CHAR(date, 'YYYY-MM') ORDER BY date DESC) AS rn
        FROM clean_nifty50_stocks
    ) t WHERE rn = 1
),
ConsistencyStats AS (
    SELECT 
        s.ticker,
        COUNT(n.nifty_m_ret) AS evaluated_months,
        SUM(CASE WHEN s.stock_m_ret > n.nifty_m_ret THEN 1 ELSE 0 END) AS months_beating_nifty
    FROM StockMonthly s
    JOIN NiftyMonthly n ON s.year_month = n.year_month
    WHERE n.nifty_m_ret IS NOT NULL
    GROUP BY s.ticker
),
StockBounds AS (
    SELECT DISTINCT
        ticker,
        FIRST_VALUE(close) OVER (PARTITION BY ticker ORDER BY date ASC) AS start_close,
        FIRST_VALUE(close) OVER (PARTITION BY ticker ORDER BY date DESC) AS end_close
    FROM clean_nifty50_stocks
),
RankedStocks AS (
    SELECT 
        b.ticker,
        b.start_close,
        b.end_close,
        ((b.end_close - b.start_close) / b.start_close) * 100 AS return_1yr_pct,
        RANK() OVER (ORDER BY ((b.end_close - b.start_close) / b.start_close) DESC) AS top_rank,
        RANK() OVER (ORDER BY ((b.end_close - b.start_close) / b.start_close) ASC) AS bottom_rank
    FROM StockBounds b
)
SELECT 
    r.top_rank AS overall_rank,
    r.ticker,
    ROUND(r.start_close::NUMERIC, 2) AS start_close,
    ROUND(r.end_close::NUMERIC, 2) AS end_close,
    ROUND(r.return_1yr_pct::NUMERIC, 2) AS return_1yr_pct,
    ROUND((r.return_1yr_pct - n.nifty_1yr_pct)::NUMERIC, 2) AS alpha_vs_nifty50_pct,
    CASE 
        WHEN r.top_rank <= 10 THEN 'Top 10 Performer'
        WHEN r.bottom_rank <= 10 THEN 'Bottom 10 Performer'
        ELSE 'Middle 30 Constituent'
    END AS rank_bucket,
    c.months_beating_nifty,
    c.evaluated_months,
    ROUND((c.months_beating_nifty::NUMERIC / c.evaluated_months) * 100, 1) AS consistency_win_rate_pct,
    CASE 
        WHEN c.months_beating_nifty >= 8 THEN 'Consistent Outperformer'
        WHEN c.months_beating_nifty <= 4 THEN 'Consistent Underperformer'
        ELSE 'Market-Line / Mixed'
    END AS consistency_classification
FROM RankedStocks r
JOIN ConsistencyStats c ON r.ticker = c.ticker
CROSS JOIN NiftyOverall n
ORDER BY r.return_1yr_pct DESC;
