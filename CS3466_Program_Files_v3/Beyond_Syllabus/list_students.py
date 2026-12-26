from db_connect import connect

conn = connect()
cursor = conn.cursor()
dept = input("Department number: ")
cursor.execute("SELECT student_id, student_name, city FROM Student "
               "WHERE dept_id = %s ORDER BY student_id", (dept,))
rows = cursor.fetchall()
for student_id, name, city in rows:
    print(f"{student_id}  {name:<12}{city}")
print(len(rows), "student(s) found.")
cursor.close()
conn.close()
