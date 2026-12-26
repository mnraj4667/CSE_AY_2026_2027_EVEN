import mysql.connector
from db_connect import connect

def show(cursor):
    cursor.execute("SELECT account_id, balance FROM Account ORDER BY account_id")
    print("Balances:", ", ".join(f"{a}: {b}" for a, b in cursor.fetchall()))

def transfer(conn, source, target, amount):
    cursor = conn.cursor()
    change = "UPDATE Account SET balance = balance + %s WHERE account_id = %s"
    try:
        cursor.execute(change, (amount, target))
        cursor.execute(change, (-amount, source))
        conn.commit()
        print(f"Transfer of {amount} completed.")
    except mysql.connector.Error as error:
        conn.rollback()
        print(f"Transfer of {amount} cancelled: {error.msg}")
    show(cursor)
    cursor.close()

conn = connect()
transfer(conn, 1001, 1002, 500)
transfer(conn, 1001, 1002, 50000)
conn.close()
