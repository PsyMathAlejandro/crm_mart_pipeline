import random
import csv
from datetime import date, timedelta

import pandas as pd
from datetime import date, datetime

products = [
    {"product_id": "P-1001", "product_name": "Sales Cloud - Enterprise", "product_family": "Sales Cloud", "list_price": 15000},
    {"product_id": "P-1002", "product_name": "Sales Cloud Pro", "product_family": "Sales Cloud", "list_price": 8000},
    {"product_id": "S-2001", "product_name": "Service Cloud - Unlimited", "product_family": "Service Cloud", "list_price": 18000},
    {"product_id": "D-3001", "product_name": "Data Cloud - Base", "product_family": "Data Cloud", "list_price": 25000},
    {"product_id": "T-4001", "product_name": "Tableau Creator", "product_family": "Tableau", "list_price": 840},
]

df_products = pd.DataFrame(products)

df_products.to_csv("files/product_catalog_extract.csv", index=False)


accounts = []
sub_names = ["Alfa","Beta", "Gamma","Acme", "WB", "FX", "RFNR", "RB", "App", "SMK", "Dino", "Dog", "Mark", "Ale"]
subsub_names = ["Inc", "Corp", "LLC", "Solutions", "Holdings", "Systems", "Group"]
industries = ["Technology", "Financial Services", "Retail", "Healthcare", "Manufacturing"]
segments = ["Enterprise", "Mid-Market", "SMB"]
NUM_ACCOUNTS = 20

for i in range(1, NUM_ACCOUNTS + 1):
    accounts.append({
        "account_id": f"A{i:03}",
        "account_name": f"{random.choice(sub_names)} {random.choice(subsub_names)}",
        "industry": random.choice(industries),
        "customer_segment": random.choice(segments)
    })

df_accounts = pd.DataFrame(accounts)
df_accounts.to_csv("files/account_master_extract.csv", index=False)


sales_reps = [
    {"sales_rep_id": "SR-10","rep_name": "Ana Flores","manager_name": "Carlos Rey","territory": "LATAM","hire_date": "2022-03-01"},
    {"sales_rep_id": "SR-11","rep_name": "Bruno Costa","manager_name": "Carlos Rey","territory": "LATAM","hire_date": "2023-05-15"},
    {"sales_rep_id": "SR-12","rep_name": "Dana White","manager_name": "Julia Chen","territory": "NORAM","hire_date": "2021-11-01"},
    {"sales_rep_id": "SR-13","rep_name": "Evan Grant","manager_name": "Julia Chen","territory": "NORAM","hire_date": "2022-08-20"},
    {"sales_rep_id": "SR-14","rep_name": "Fiona Lee","manager_name": "Raj Patel","territory": "EMEA","hire_date": "2023-01-10"}
]

df_sales_rep = pd.DataFrame(sales_reps)
df_sales_rep["hire_date"] = pd.to_datetime(df_sales_rep["hire_date"])

df_sales_rep.to_csv("files/sales_rep_master_extract.csv", index=False)

orders = []

NUM_OPPORTUNITIES = 30
NUM_ORDERS = 100

# 1️⃣ Crear oportunidades
opportunities = []

start_date = datetime(2025, 1, 1)


for i in range(1, NUM_OPPORTUNITIES + 1):
    open_date = start_date + timedelta(days=random.randint(0, 120))
    close_date = open_date + timedelta(days=random.randint(10, 60))

    rep = df_sales_rep.sample(1).iloc[0]
    account = df_accounts.sample(1).iloc[0]

    opportunities.append({
        "opportunity_id": f"OPP-{500+i}",
        "account_id": account["account_id"],
        "sales_rep_id": rep["sales_rep_id"],
        "opty_open_date": open_date.date(),
        "close_date": close_date.date()
    })

opps_df = pd.DataFrame(opportunities)

orders = []

for i in range(1, NUM_ORDERS + 1):
    opp = opps_df.sample(1).iloc[0]
    product = df_products.sample(1).iloc[0]
    quantity = random.randint(1, 10)
    list_price = product["list_price"]
    unit_price = round(list_price * random.uniform(0.95, 1.05), 2)
    
    total_revenue = quantity * unit_price
    
    discount = round(total_revenue * random.uniform(0, 0.25), 2)

    orders.append({
        "order_id": f"ORD-{i:04}",
        "opportunity_id": opp["opportunity_id"],
        "account_id": opp["account_id"],
        "sales_rep_id": opp["sales_rep_id"],
        "opty_open_date": opp["opty_open_date"],
        "opty_close_date": opp["close_date"],
        "product_id": product["product_id"],
        "quantity": quantity,
        "unit_price": unit_price,
        "line_item_discount": discount
    })

orders_df = pd.DataFrame(orders)

orders_df.to_csv("files/sales_orders_extract.csv", index=False)


