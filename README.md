# Textile Engineering Production Analysis (Python, SQL, XGBoost)

Analysis of 1,000 textile production runs (11 variables: machine speed, temperature, humidity, vibration, energy use, production and defect counts, maintenance and alert flags).

**Dataset:** [Textile Engineering Production Dataset (Kaggle, CC0)](https://www.kaggle.com/datasets/zara2099/textile-engineering-production-dataset). The CSV is included in this repo.

## Key findings

- **The dataset appears to be synthetic.** Defect rates barely change across speed, temperature, vibration or maintenance bands, and the process variables are almost uncorrelated with each other.
- **`defective_product` is a derived label.** It equals `defect_count > 5` or `maintenance_required == 1` in all 1,000 rows. A model that includes those columns scores 100%, which is data leakage and not real predictive power.
- **Without leakage, nothing is predictable.** XGBoost on the sensor and operating variables gives ROC AUC of about 0.53 (defects), 0.46 (maintenance) and 0.50 (alerts), which is close to random guessing.
- **Alerts do not track the process.** 150 runs were flagged for maintenance with no alert, and the defect rate is nearly the same with and without an alert (3.89% vs 3.93%).

## Contents

| File | What it does |
|---|---|
| `RQ1.ipynb` | Descriptive statistics and correlation heatmap |
| `RQ2.ipynb` | Predicting `maintenance_required` (with and without leaky feature) |
| `RQ3.ipynb` | Predicting `defective_product`, including the leakage check |
| `RQ4.ipynb` | Predicting `alert_triggered`, compared with an "always no alert" baseline |
| `queries.sql` | 8 SQL queries: aggregations, CASE bands, subquery, window function |
| `textile.db` | SQLite database (table `production`, 1,000 rows plus a `run_id`) |
| `textile_engineering_dataset.csv` | Source data |

Each notebook saves its results as `RQn_table.csv` and `RQn_figure.pdf`.

## SQL analysis

`queries.sql` runs on `textile.db` (open it with DB Browser for SQLite, or `sqlite3 textile.db < queries.sql`). Examples: overall defect rate 3.89% (4,949 defects in 127,096 units), defect rate by speed and maintenance band, energy per unit by temperature band, and the top 10 worst runs using `RANK() OVER`.

## Run locally

```bash
pip install -r requirements.txt
jupyter notebook
```

Open any `RQ*.ipynb` and run all cells. Models use XGBoost with an 80/20 split and `random_state=42`.
