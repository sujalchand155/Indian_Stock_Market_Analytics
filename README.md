# 📈 Indian Stock Market Data Analytics | 2025–2026

![Python](https://img.shields.io/badge/Python-3.13-3776AB?style=for-the-badge&logo=python&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16+-336791?style=for-the-badge&logo=postgresql&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-Desktop-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)
![Excel](https://img.shields.io/badge/Microsoft%20Excel-Analytics-217346?style=for-the-badge&logo=microsoftexcel&logoColor=white)
![Status](https://img.shields.io/badge/Project-Completed-047857?style=for-the-badge)

An end-to-end **Indian Stock Market Analytics project** analyzing NSE benchmark indices, sectoral performance, market volatility, and Nifty 50 constituents over a one-year period (09 December 2025 – 09 December 2026).

Built using Python, PostgreSQL, Microsoft Excel, and Power BI, this project transforms raw market data into actionable insights through an automated ETL pipeline, advanced SQL analytics, financial feature engineering, and an interactive three-page executive dashboard.

**Project at a Glance**

| Metric | Details |
|---|---|
| Analysis Period | 09 Dec 2025 – 09 Dec 2026 |
| Trading Sessions | 246 |
| Raw CSV Files | 59 |
| Total Raw Records | 14,558 |
| Market Indices | 9 |
| Nifty 50 Constituents | 50 |
| Cleaned Index Records | 2,208 |
| Cleaned Stock Records | 12,350 |
| Analytical Tasks | 4 |
| Key Findings | 12 |
| Dashboard Pages | 3 |

---

## 📑 Table of Contents

1. [Business Problem](#-business-problem)
2. [Project Objectives](#-project-objectives)
3. [Technology Stack](#-technology-stack)
4. [Data Pipeline & Architecture](#-data-pipeline--architecture)
5. [Dataset & Database Schema](#-dataset--database-schema)
6. [Analytical Tasks](#-analytical-tasks)
7. [Key Analytical Findings](#-key-analytical-findings)
8. [Power BI Dashboard](#-power-bi-dashboard)
9. [Repository Structure](#-repository-structure)
10. [How to Reproduce](#-how-to-reproduce)
11. [Skills Demonstrated](#-skills-demonstrated)
12. [Author](#-author)

---

## 🎯 Business Problem

A single headline return often fails to represent the actual behavior of the stock market.

During the December 2025 – December 2026 analysis period, the Nifty 50 delivered a relatively flat point-to-point return of **+0.48%**. However, this headline figure concealed significant market corrections, volatility fluctuations, and substantial differences in sectoral performance.

This project investigates the underlying market behavior to answer important analytical questions:

- How did the Nifty 50 perform throughout the year?
- When did major market corrections occur?
- Which sectors outperformed or underperformed the benchmark?
- How did volatility evolve across different market conditions?
- Which Nifty 50 stocks generated the highest returns?
- Which stocks demonstrated consistent outperformance?

The objective is to move beyond headline market returns and provide a deeper, data-driven understanding of market performance and risk.

## 🎯 Project Objectives

The analysis is structured around five major objectives:

**1. Automated Data Engineering & Validation**

- Ingest 59 raw CSV files covering 9 market indices and 50 Nifty 50 constituents.
- Standardize inconsistent column names and data formats.
- Handle missing values, duplicates, and data quality issues.
- Build consolidated datasets for downstream analysis.

**2. Nifty 50 Trend & Correction Analysis**

- Analyze daily and monthly market returns.
- Identify major corrections using drawdown analysis.
- Evaluate market trends using 50-day and 200-day Simple Moving Averages.
- Understand changes in market direction and momentum.

**3. Sectoral Benchmarking & Risk-Return Analysis**

- Compare 8 NSE sectoral indices against the Nifty 50.
- Evaluate annual returns, volatility, alpha, and maximum drawdown.
- Identify sectors delivering stronger risk-adjusted performance.

**4. Volatility & Extreme Market Movement Analysis**

- Compare Nifty 50 and Bank Nifty volatility.
- Calculate rolling 21-day annualized volatility.
- Examine volatility clustering.
- Measure the frequency of extreme daily market movements.

**5. Nifty 50 Constituent Performance Analysis**

- Rank all 50 constituent stocks based on annual returns.
- Calculate excess returns relative to the Nifty 50.
- Evaluate monthly outperformance consistency.
- Identify leading and underperforming stocks.

---

## 🛠️ Technology Stack

| Technology | Purpose |
|---|---|
| Python 3.13 | Data cleaning, transformation and feature engineering |
| Pandas | Data manipulation and analysis |
| NumPy | Numerical calculations |
| Jupyter Notebook | Exploratory data analysis and ETL pipeline |
| PostgreSQL | Relational database and analytical queries |
| SQL | Window functions, ranking and aggregations |
| Microsoft Excel | Data inspection and validation |
| Power BI Desktop | Interactive dashboards and visualization |

---

## 🏗️ Data Pipeline & Architecture

The project follows a structured ETL (Extract, Transform, Load) workflow.

```text
              RAW MARKET DATA
                     |
                     ▼
       59 CSV Files (9 Indices + 50 Stocks)
                     |
                     ▼
          PYTHON ETL PIPELINE
          01_data_cleaning_pipeline.ipynb
                     |
          ┌──────────┴──────────┐
          ▼                     ▼
    DATA CLEANING         FEATURE ENGINEERING
          |                     |
          └──────────┬──────────┘
                     |
                     ▼
          CLEANED MASTER DATASETS
                     |
          ┌──────────┴──────────┐
          ▼                     ▼
      POSTGRESQL             POWER BI
          |                     |
          ▼                     ▼
    SQL ANALYTICS       INTERACTIVE DASHBOARD
          |                     |
          └──────────┬──────────┘
                     |
                     ▼
          ACTIONABLE INSIGHTS
```

### Six-Stage ETL Process

**Stage 1: Data Ingestion**

- Imported 59 raw CSV files.
- Combined data from 9 NSE indices and 50 Nifty 50 stocks.
- Loaded the datasets into Pandas DataFrames.

**Stage 2: Header Standardization**

- Flattened multi-level Yahoo Finance column headers.
- Standardized OHLCV column names.
- Ensured consistent structures across files.

**Stage 3: Data Cleaning**

- Converted dates into ISO format (`YYYY-MM-DD`).
- Validated numerical market values.
- Removed duplicate records.
- Standardized stock and index identifiers.

**Stage 4: Data Transformation**

- Mapped index identifiers to readable names.
- Converted stock symbols into canonical names.
- Removed `.NS` suffixes from stock tickers.
- Organized records into consolidated datasets.

**Stage 5: Feature Engineering**

Created additional financial metrics:

- `Daily_Return_Pct`
- `Rolling_21D_Vol_Ann`
- `Drawdown_Pct`
- `SMA_50`
- `SMA_200`

**Stage 6: Export & Database Integration**

- Exported cleaned datasets into CSV format.
- Loaded the datasets into PostgreSQL.
- Prepared structured data for SQL analysis and Power BI visualization.

---

## 🗄️ Dataset & Database Schema

The project uses two consolidated datasets.

### 1. Cleaned Indices Dataset

File: `clean_indices_daily.csv`

| Attribute | Details |
|---|---|
| Records | 2,208 |
| Columns | 12 |
| Coverage | 9 market indices |
| Frequency | Daily |

Includes the Nifty 50 benchmark and eight sectoral indices.

### 2. Cleaned Nifty 50 Stocks Dataset

File: `clean_nifty50_stocks.csv`

| Attribute | Details |
|---|---|
| Records | 12,350 |
| Columns | 8 |
| Coverage | 50 constituent stocks |
| Frequency | Daily |

Contains historical OHLCV data and engineered daily returns.

### PostgreSQL Database

**Database Name:** `indian_stock_market`

The cleaned datasets are stored in relational tables for structured querying and analysis.

- `clean_indices_daily`
- `clean_nifty50_stocks`

---

## 📊 Analytical Tasks

### Task 1: Nifty 50 Market Trend & Correction Analysis

**Objective:** Understand the overall market trajectory and identify significant corrections.

Key analysis:
- Daily and monthly return calculations.
- Monthly performance attribution.
- Maximum drawdown analysis.
- Identification of major corrections exceeding 10%.
- Trend classification using SMA 50 and SMA 200.

### Task 2: Sectoral Performance & Risk-Return Benchmarking

**Objective:** Identify which sectors performed best relative to the Nifty 50.

Sectoral indices analyzed:

1. Pharma
2. Metal
3. Bank Nifty
4. Realty
5. Energy
6. Auto
7. IT
8. FMCG

Key metrics:
- Annual return
- Alpha
- Annualized volatility
- Maximum drawdown
- Return-to-volatility ratio

### Task 3: Volatility Clustering & Extreme Market Movements

**Objective:** Compare market risk and volatility patterns between Nifty 50 and Bank Nifty.

Key analysis:
- Daily return distribution.
- Rolling 21-day annualized volatility.
- Volatility clustering.
- Frequency of extreme daily movements.

Thresholds evaluated:

- Absolute daily return greater than 1.0%.
- Absolute daily return greater than 1.5%.
- Absolute daily return greater than 2.0%.

### Task 4: Nifty 50 Constituent Alpha & Consistency Screener

**Objective:** Evaluate individual stock performance and identify consistent outperformers.

Key analysis:
- Annual stock return ranking.
- Excess return relative to Nifty 50.
- Monthly outperformance win rate.
- Identification of top-performing and underperforming constituents.

---

## 💡 Key Analytical Findings (12 Insights)

The project produces 12 evidence-based findings across four analytical tasks.

The findings cover:

| Task | Analytical Focus | Insights |
|---|---|---:|
| Task 1 | Nifty 50 trends and corrections | 3 |
| Task 2 | Sectoral performance and risk-return | 3 |
| Task 3 | Volatility and extreme movements | 3 |
| Task 4 | Stock performance and consistency | 3 |
| **Total** | | **12** |

Each finding is supported by calculated metrics and analytical outputs.

*Add your actual 12 findings and their numerical evidence here. This section should highlight the strongest discoveries rather than repeat the analysis methodology.*

---

## 📊 Interactive Power BI Dashboard

The project includes a three-page interactive executive dashboard designed to communicate market performance, risk, and stock-level insights.

**Dashboard Page 1 – Nifty 50 Market Overview**

Focus:
- Market performance and return trends.
- Monthly market movements.
- Major drawdown periods.
- Moving average-based trend analysis.

**Dashboard Page 2 – Sectoral Performance & Risk Analysis**

Focus:
- Sector-wise return comparison.
- Risk and volatility benchmarking.
- Alpha and maximum drawdown.
- Risk-return efficiency.

**Dashboard Page 3 – Nifty 50 Stock Screener**

Focus:
- Individual stock performance.
- Top-performing constituents.
- Excess returns against Nifty 50.
- Monthly outperformance consistency.

### Dashboard Preview

Add screenshots of your three dashboard pages below:

```markdown
![Market Overview](images/market_overview.png)

![Sector Analysis](images/sector_analysis.png)

![Stock Screener](images/stock_screener.png)
```

---

## 📁 Repository Structure

```text
Indian_Stock_Market_Analysis/
│
├── 01_Raw_Data/
│   ├── Indices/
│   └── Nifty50_Stocks/
│
├── 02_Cleaned_Data/
│   ├── clean_indices_daily.csv
│   └── clean_nifty50_stocks.csv
│
├── 03_Notebooks/
│   └── 01_data_cleaning_pipeline.ipynb
│
├── 04_SQL/
│   ├── Task_1A/
│   ├── Task_2/
│   ├── Task_3/
│   └── Task_4/
│
├── 05_PowerBI/
│   └── Indian_Stock_Market_Dashboard.pbix
│
├── 06_Reports/
│
├── README.md
└── requirements.txt
```

*Adjust folder and file names to match the actual repository.*

---

## 🚀 How to Reproduce

Follow these steps to run the project locally.

### Prerequisites

- Python 3.13
- PostgreSQL 16 or later
- pgAdmin
- Jupyter Notebook
- Microsoft Power BI Desktop

### Step 1: Clone the Repository

```bash
git clone https://github.com/YOUR_USERNAME/Indian_Stock_Market_Analysis.git

cd Indian_Stock_Market_Analysis
```

### Step 2: Create a Virtual Environment

```bash
python -m venv .venv
```

Activate it:

**Windows:**

```bash
.venv\Scripts\activate
```

### Step 3: Install Dependencies

```bash
pip install -r requirements.txt
```

### Step 4: Run the ETL Pipeline

Open Jupyter Notebook:

```bash
jupyter notebook
```

Navigate to:

```text
03_Notebooks/01_data_cleaning_pipeline.ipynb
```

Execute the notebook cells to reproduce the cleaning and feature engineering process.

### Step 5: Set Up PostgreSQL

Create a database:

```sql
CREATE DATABASE indian_stock_market;
```

Import the cleaned CSV datasets into the corresponding PostgreSQL tables.

### Step 6: Execute SQL Analytics

Navigate to the `04_SQL/` directory and execute the queries for Tasks 1–4.

### Step 7: Open the Power BI Dashboard

Open the `.pbix` file inside `05_PowerBI/` using Power BI Desktop.

Configure the data source connection if required.

---

## 🧠 Skills Demonstrated

This project demonstrates practical experience in:

**Data Analytics**
- Exploratory Data Analysis (EDA)
- Financial time-series analysis
- Statistical analysis
- Trend and volatility analysis
- Risk-return evaluation

**Data Engineering**
- ETL pipeline development
- Data cleaning and transformation
- Feature engineering
- Data validation
- Dataset consolidation

**SQL & Database Management**
- PostgreSQL
- Joins and aggregations
- CTEs
- Window functions
- Ranking and analytical queries

**Business Intelligence**
- Power BI dashboard development
- KPI design
- Data visualization
- Comparative analysis
- Insight generation

---

## 👨‍💻 Author

**Sujal Chand**

AIML Undergraduate | Data Analytics | Machine Learning

Lokmanya Tilak College of Engineering

Interested in transforming raw data into meaningful insights through data analytics, visualization, and intelligent systems.

**Connect with me:**

- GitHub: [Sujal Chand](https://github.com/sujalchand155)
- LinkedIn: [Add LinkedIn Profile URL]

---

⭐ If you find this project interesting, consider giving the repository a star!

**Disclaimer:** This project is intended for educational and analytical purposes only. Historical market performance does not guarantee future returns and should not be considered investment advice.
