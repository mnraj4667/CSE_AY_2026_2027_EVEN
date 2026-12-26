# Shared connection function; the password is never stored in the program
from getpass import getpass
import mysql.connector

def connect():
    return mysql.connector.connect(
        host="localhost", user="lab_app",
        password=getpass("Database password: "), database="dbms_lab")
