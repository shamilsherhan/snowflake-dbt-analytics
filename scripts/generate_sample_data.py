"""
Generate sample supply chain data and load it into Snowflake.

Usage:
    pip install snowflake-connector-python faker
    python generate_sample_data.py

Environment variables required:
    SNOWFLAKE_ACCOUNT   - Snowflake account identifier
    SNOWFLAKE_USER      - Snowflake username
    SNOWFLAKE_PASSWORD  - Snowflake password
    SNOWFLAKE_DATABASE  - Target database (default: ANALYTICS)
    SNOWFLAKE_SCHEMA    - Target schema (default: RAW)
    SNOWFLAKE_WAREHOUSE - Compute warehouse (default: TRANSFORMING)
"""

import os
import random
from datetime import datetime, timedelta

try:
    import snowflake.connector
except ImportError:
    snowflake = None

try:
    from faker import Faker
except ImportError:
    Faker = None


# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------

NUM_SUPPLIERS = 50
NUM_PRODUCTS = 200
NUM_ORDERS = 5000
NUM_INVENTORY_MOVEMENTS = 10000

WAREHOUSES = ["WH-EAST-01", "WH-WEST-01", "WH-CENTRAL-01", "WH-SOUTH-01"]
MOVEMENT_TYPES = ["RECEIPT", "SHIPMENT", "ADJUSTMENT", "RETURN", "TRANSFER"]
ORDER_STATUSES = ["PENDING", "CONFIRMED", "SHIPPED", "DELIVERED", "CANCELLED"]

START_DATE = datetime(2022, 1, 1)
END_DATE = datetime(2025, 12, 31)


def random_date(start: datetime, end: datetime) -> datetime:
    delta = end - start
    return start + timedelta(days=random.randint(0, delta.days))


# ---------------------------------------------------------------------------
# Data generators
# ---------------------------------------------------------------------------

def generate_suppliers(fake: "Faker") -> list[dict]:
    suppliers = []
    regions = ["North America", "EMEA", "APAC", "LATAM"]
    for i in range(1, NUM_SUPPLIERS + 1):
        country = fake.country()
        suppliers.append({
            "supplier_id": i,
            "supplier_name": fake.company(),
            "contact_name": fake.name(),
            "contact_email": fake.company_email(),
            "phone_number": fake.phone_number()[:20],
            "address_line_1": fake.street_address(),
            "city": fake.city(),
            "state_province": fake.state() if random.random() > 0.3 else None,
            "country_code": fake.country_code(),
            "country": country,
            "region": random.choice(regions),
            "lead_time_days": random.randint(3, 60),
            "rating": round(random.uniform(1.0, 5.0), 2),
            "is_active": random.choice(["true", "false"]) if random.random() > 0.9 else "true",
            "created_at": fake.date_time_between(start_date="-3y", end_date="-1y").isoformat(),
            "updated_at": fake.date_time_between(start_date="-1y", end_date="now").isoformat(),
        })
    return suppliers


def generate_products(fake: "Faker") -> list[dict]:
    products = []
    units = ["EACH", "KG", "LITER", "METER", "BOX"]
    for i in range(1, NUM_PRODUCTS + 1):
        products.append({
            "product_id": i,
            "product_name": f"{fake.word().capitalize()} {fake.word().capitalize()} {random.choice(['Widget', 'Component', 'Assembly', 'Module', 'Part'])}",
            "sku": f"SKU-{i:05d}",
            "category_id": random.randint(1, 10),
            "unit_price_cents": random.randint(100, 500000),
            "weight_kg": round(random.uniform(0.01, 500.0), 3),
            "unit_of_measure": random.choice(units),
            "is_active": "true" if random.random() > 0.1 else "false",
            "created_at": fake.date_time_between(start_date="-3y", end_date="-1y").isoformat(),
            "updated_at": fake.date_time_between(start_date="-1y", end_date="now").isoformat(),
        })
    return products


def generate_orders(fake: "Faker") -> list[dict]:
    orders = []
    for i in range(1, NUM_ORDERS + 1):
        order_date = random_date(START_DATE, END_DATE)
        lead_days = random.randint(3, 45)
        expected = order_date + timedelta(days=lead_days)
        actual_offset = random.randint(-5, 10)
        status = random.choice(ORDER_STATUSES)
        actual_delivery = (expected + timedelta(days=actual_offset)) if status == "DELIVERED" else None

        orders.append({
            "order_id": i,
            "product_id": random.randint(1, NUM_PRODUCTS),
            "supplier_id": random.randint(1, NUM_SUPPLIERS),
            "order_date": order_date.strftime("%Y-%m-%d"),
            "expected_delivery_date": expected.strftime("%Y-%m-%d"),
            "actual_delivery_date": actual_delivery.strftime("%Y-%m-%d") if actual_delivery else None,
            "quantity": random.randint(1, 1000),
            "unit_price_cents": random.randint(100, 500000),
            "discount_cents": random.randint(0, 5000),
            "status": status,
            "order_notes": fake.sentence() if random.random() > 0.7 else None,
            "created_at": order_date.isoformat(),
            "updated_at": (order_date + timedelta(days=random.randint(0, 30))).isoformat(),
        })
    return orders


def generate_inventory(fake: "Faker") -> list[dict]:
    movements = []
    for i in range(1, NUM_INVENTORY_MOVEMENTS + 1):
        mvmt_type = random.choice(MOVEMENT_TYPES)
        qty = random.randint(1, 500)
        if mvmt_type in ("SHIPMENT",):
            qty = -qty

        movements.append({
            "inventory_id": i,
            "product_id": random.randint(1, NUM_PRODUCTS),
            "warehouse_location": random.choice(WAREHOUSES),
            "movement_type": mvmt_type,
            "quantity_changed": qty,
            "quantity_on_hand": random.randint(0, 10000),
            "movement_date": random_date(START_DATE, END_DATE).strftime("%Y-%m-%d"),
            "reference_number": f"REF-{random.randint(100000, 999999)}",
            "notes": fake.sentence() if random.random() > 0.8 else None,
            "created_at": fake.date_time_between(start_date="-3y", end_date="now").isoformat(),
        })
    return movements


# ---------------------------------------------------------------------------
# Snowflake loader
# ---------------------------------------------------------------------------

DDL = {
    "suppliers": """
        CREATE TABLE IF NOT EXISTS {schema}.suppliers (
            supplier_id     INT,
            supplier_name   VARCHAR,
            contact_name    VARCHAR,
            contact_email   VARCHAR,
            phone_number    VARCHAR,
            address_line_1  VARCHAR,
            city            VARCHAR,
            state_province  VARCHAR,
            country_code    VARCHAR(3),
            country         VARCHAR,
            region          VARCHAR,
            lead_time_days  INT,
            rating          NUMERIC(3,2),
            is_active       VARCHAR,
            created_at      TIMESTAMP_NTZ,
            updated_at      TIMESTAMP_NTZ
        )
    """,
    "products": """
        CREATE TABLE IF NOT EXISTS {schema}.products (
            product_id      INT,
            product_name    VARCHAR,
            sku             VARCHAR,
            category_id     INT,
            unit_price_cents INT,
            weight_kg       NUMERIC(10,3),
            unit_of_measure VARCHAR,
            is_active       VARCHAR,
            created_at      TIMESTAMP_NTZ,
            updated_at      TIMESTAMP_NTZ
        )
    """,
    "orders": """
        CREATE TABLE IF NOT EXISTS {schema}.orders (
            order_id                INT,
            product_id              INT,
            supplier_id             INT,
            order_date              DATE,
            expected_delivery_date  DATE,
            actual_delivery_date    DATE,
            quantity                INT,
            unit_price_cents        INT,
            discount_cents          INT,
            status                  VARCHAR,
            order_notes             VARCHAR,
            created_at              TIMESTAMP_NTZ,
            updated_at              TIMESTAMP_NTZ
        )
    """,
    "inventory": """
        CREATE TABLE IF NOT EXISTS {schema}.inventory (
            inventory_id        INT,
            product_id          INT,
            warehouse_location  VARCHAR,
            movement_type       VARCHAR,
            quantity_changed    INT,
            quantity_on_hand    INT,
            movement_date       DATE,
            reference_number    VARCHAR,
            notes               VARCHAR,
            created_at          TIMESTAMP_NTZ
        )
    """,
}


def load_to_snowflake(
    suppliers: list[dict],
    products: list[dict],
    orders: list[dict],
    inventory: list[dict],
) -> None:
    if snowflake is None:
        raise ImportError("snowflake-connector-python is required. Install with: pip install snowflake-connector-python")

    account = os.environ["SNOWFLAKE_ACCOUNT"]
    user = os.environ["SNOWFLAKE_USER"]
    password = os.environ["SNOWFLAKE_PASSWORD"]
    database = os.environ.get("SNOWFLAKE_DATABASE", "ANALYTICS")
    schema = os.environ.get("SNOWFLAKE_SCHEMA", "RAW")
    warehouse = os.environ.get("SNOWFLAKE_WAREHOUSE", "TRANSFORMING")

    conn = snowflake.connector.connect(
        account=account,
        user=user,
        password=password,
        database=database,
        schema=schema,
        warehouse=warehouse,
    )

    cur = conn.cursor()
    try:
        cur.execute(f"CREATE SCHEMA IF NOT EXISTS {schema}")

        for table_name, ddl in DDL.items():
            cur.execute(ddl.format(schema=schema))
            cur.execute(f"TRUNCATE TABLE IF EXISTS {schema}.{table_name}")

        # --- Insert helpers ---
        def insert_rows(table: str, rows: list[dict]) -> None:
            if not rows:
                return
            columns = list(rows[0].keys())
            col_str = ", ".join(columns)
            placeholders = ", ".join(["%s"] * len(columns))
            sql = f"INSERT INTO {schema}.{table} ({col_str}) VALUES ({placeholders})"
            values = [tuple(row[c] for c in columns) for row in rows]
            cur.executemany(sql, values)

        insert_rows("suppliers", suppliers)
        insert_rows("products", products)
        insert_rows("orders", orders)
        insert_rows("inventory", inventory)

        print(f"Loaded {len(suppliers)} suppliers, {len(products)} products, "
              f"{len(orders)} orders, {len(inventory)} inventory movements "
              f"into {database}.{schema}")
    finally:
        cur.close()
        conn.close()


# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

def main() -> None:
    if Faker is None:
        raise ImportError("faker is required. Install with: pip install faker")

    fake = Faker()
    Faker.seed(42)
    random.seed(42)

    print("Generating sample data...")
    suppliers = generate_suppliers(fake)
    products = generate_products(fake)
    orders = generate_orders(fake)
    inventory = generate_inventory(fake)

    print(f"  Suppliers:  {len(suppliers)}")
    print(f"  Products:   {len(products)}")
    print(f"  Orders:     {len(orders)}")
    print(f"  Inventory:  {len(inventory)}")

    if os.environ.get("SNOWFLAKE_ACCOUNT"):
        load_to_snowflake(suppliers, products, orders, inventory)
    else:
        print("\nSnowflake credentials not found in environment variables.")
        print("Set SNOWFLAKE_ACCOUNT, SNOWFLAKE_USER, and SNOWFLAKE_PASSWORD to load data.")
        print("Data generation completed successfully (dry run).")


if __name__ == "__main__":
    main()
