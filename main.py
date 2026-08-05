import pandas as pd
import mysql.connector
from sqlalchemy import create_engine
import os

PASSWORD = '1234'

def run_pipeline():
    print("🚀 Starting E-Commerce Analytics Pipeline...")
    
    print("📥 Loading data into MySQL...")
    load_data_to_mysql()
    
    print("📊 Generating daily report...")
    generate_report()
    
    print("✅ Pipeline completed successfully!")

def load_data_to_mysql():
    engine = create_engine(f'mysql+mysqlconnector://root:{PASSWORD}@localhost/olist')
    
    files = {
        'customers': 'olist_customers_dataset.csv',
        'orders': 'olist_orders_dataset.csv',
        'order_items': 'olist_order_items_dataset.csv',
        'products': 'olist_products_dataset.csv',
        'payments': 'olist_order_payments_dataset.csv'
    }
    
    for table, file in files.items():
        df = pd.read_csv(file)
        df.to_sql(table, engine, if_exists='replace', index=False)
        print(f"✅ Loaded {table}")

def generate_report():
    conn = mysql.connector.connect(
        host='localhost',
        user='root',
        password=PASSWORD,
        database='olist'
    )
    
    with pd.ExcelWriter('daily_sales_report.xlsx', engine='openpyxl') as writer:
        df1 = pd.read_sql("SELECT * FROM customer_lifetime_value ORDER BY total_spent DESC LIMIT 10", conn)
        df1.to_excel(writer, sheet_name='Top Customers', index=False)
        
        df2 = pd.read_sql("""
            SELECT DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS month,
                   SUM(oi.price + oi.freight_value) AS revenue
            FROM orders o 
            JOIN order_items oi ON o.order_id = oi.order_id
            GROUP BY month ORDER BY month
        """, conn)
        df2.to_excel(writer, sheet_name='Sales Trend', index=False)
    
    conn.close()
    print(f"✅ Report generated: {os.path.abspath('daily_sales_report_two.xlsx')}")

if __name__ == "__main__":
    run_pipeline()