# Practice database only: shows why SQL must not be built from user input
from db_connect import connect

conn = connect()
cursor = conn.cursor()
name = input("Student name: ")

unsafe = "SELECT student_name, email FROM Student WHERE student_name = '" + name + "'"
print("\nUnsafe SQL:", unsafe)
cursor.execute(unsafe)
print("Rows returned by the unsafe query:", len(cursor.fetchall()))

safe = "SELECT student_name, email FROM Student WHERE student_name = %s"
cursor.execute(safe, (name,))
print("Rows returned by the parameterized query:", len(cursor.fetchall()))
cursor.close()
conn.close()
