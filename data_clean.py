import pandas as pd 
import mysql.connector
from sqlalchemy import create_engine 
from datetime import datetime

customers = pd.read_csv('olist_customers_dataset.csv')
orders = pd.read_csv('olist_orders_dataset.csv')
order_items = pd.read_csv('olist_order_items_dataset.csv')
products = pd.read_csv('olist_products_dataset.csv')
payments = pd.read_csv('olist_order_payments_dataset.csv')
sellers = pd.read_csv('olist_sellers_dataset.csv')
reviews = pd.read_csv('olist_order_reviews_dataset.csv')

# engine =create_engine('mysql://root:1234@localhost/temp')
engine = create_engine('mysql+mysqlconnector://root:1234@localhost/olist')
customers.to_sql('customers', engine, if_exists='replace', index=False)
orders.to_sql('orders', engine, if_exists='replace', index=False)
order_items.to_sql('order_items', engine, if_exists='replace', index=False)
products.to_sql('products', engine, if_exists='replace', index=False)
payments.to_sql('payments', engine, if_exists='replace', index=False)
sellers.to_sql('sellers', engine, if_exists='replace', index=False)
reviews.to_sql('reviews', engine, if_exists='replace', index=False)

print("success")





conn = mysql.connector.connect(
    host='localhost',
    user='root',
    password='1234',
    database='olist'
)


with pd.ExcelWriter('daily_sales_report.xlsx') as writer:
    
    
    df1 = pd.read_sql("""
        SELECT customer_unique_id, total_spent 
        FROM customer_lifetime_value 
        ORDER BY total_spent DESC LIMIT 10
    """, conn)
    df1.to_excel(writer, sheet_name='Top Customers', index=False)
    
   
    df2 = pd.read_sql("""
        SELECT DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS month,
               SUM(oi.price + oi.freight_value) AS revenue
        FROM orders o
        INNER JOIN order_items oi ON o.order_id = oi.order_id
        WHERE order_status = 'delivered'
        GROUP BY month
        ORDER BY month
    """, conn)
    df2.to_excel(writer, sheet_name='Sales Trend', index=False)

print(f" Report generated: daily_sales_report.xlsx at {datetime.now()}")