import mysql.connector
from dotenv import load_dotenv
import os

load_dotenv()

try:
    connection = mysql.connector.connect(
        host=os.getenv("DB_HOST", "localhost"),
        port=int(os.getenv("DB_PORT", "3306")),
        user="shop_customer",
        password=os.getenv("DB_CUSTOMER_PASSWORD"),
        database="shopsphere"
    )

    if connection.is_connected():
        print("MySQL connected successfully!")

        cursor = connection.cursor()
        cursor.execute("SELECT * FROM vw_public_catalogue")
        products = cursor.fetchall()

        print("Total products:", len(products))

        cursor.close()
        connection.close()

except mysql.connector.Error as e:
    print("MySQL Connection Error:", e)
