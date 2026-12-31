# MySQL Automation — Olist E-Commerce Data Pipeline

Automated ETL and analytics pipeline that loads the Brazilian E-Commerce Public Dataset by Olist into MySQL, builds cleaned analytical tables, runs SQL business queries, and exports an Excel report.

## Repository Contents

- `main.py` — Automated Python pipeline: loads 5 core Olist CSVs (`customers`, `orders`, `order_items`, `products`, `payments`) into MySQL via SQLAlchemy and exports `daily_sales_report.xlsx` (`Top Customers` and `Sales Trend` sheets).
- `data_clean.py` — Extended loader script supporting 7 Olist CSVs (adds `sellers` and `reviews`) and generating `daily_sales_report.xlsx`.
- `Project_sql _finished.sql` — MySQL data quality checks, derived tables (`clean_orders`, `customer_lifetime_value`, `product_performance`), and 5 business analysis queries:
  1. Top 10 Customers by Lifetime Value
  2. Best Selling Product Categories
  3. Monthly Sales Trend
  4. RFM Customer Segmentation
  5. Payment Method Analysis
- `olist_customers_dataset.csv` — Sample/customers dataset file.

## Dataset

Download the complete 9-file dataset from Kaggle: [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).

## Tech Stack

- Python 3 (`pandas`, `sqlalchemy`, `mysql-connector-python`, `openpyxl`)
- MySQL 8.0+
- Excel (`.xlsx` reporting)

## Setup & Usage

1. Install Python dependencies:
   ```bash
   pip install pandas sqlalchemy mysql-connector-python openpyxl
   ```
2. Create the `olist` database in MySQL and update the MySQL credentials in `main.py` / `data_clean.py`.
3. Place the Olist CSV files in the project directory (or import them directly into MySQL), then run:
   ```bash
   python main.py
   ```
4. Execute `Project_sql _finished.sql` in MySQL to build the analytical tables and run the business queries.
