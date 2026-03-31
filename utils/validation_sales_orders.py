import pandas as pd

def validate_sales_orders(path: str) -> None:
    
    df = pd.read_csv(path)
    invalid_rows = df[(df["quantity"]<= 0) | (df["unit_price"] <= 0)]
    #if df_invalid_rows has information that means information has invalid rows
    if not invalid_rows.empty:
        raise Exception(
            f"Data quality check failed. "
            f"Found {len(invalid_rows)} rows with non-positive "
            f"quantity or unit_price."
        )


SALES_ORDERS_PATH = "s3://sales-data/raw/sales_orders_extract.csv"


validate_task = PythonOperator(
    task_id="validate_sales_orders",
    python_callable=validate_sales_orders,
    op_args=[SALES_ORDERS_PATH]
)