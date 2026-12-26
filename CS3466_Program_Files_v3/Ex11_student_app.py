# Student Records Application using Python and MongoDB
from pymongo import MongoClient, ASCENDING
from pymongo.errors import DuplicateKeyError

client = MongoClient("mongodb://127.0.0.1:27017/")
students = client["dbms_lab_mongo"]["app_students"]
students.create_index([("studentId", ASCENDING)], unique=True)

def read_int(message, low, high):
    while True:
        try:
            value = int(input(message))
            if low <= value <= high:
                return value
        except ValueError:
            pass
        print(f"Enter a whole number from {low} to {high}.")

def add_student():
    record = {"studentId": read_int("Student ID: ", 1, 999999),
              "name": input("Name: ").strip(),
              "department": input("Department: ").strip().upper(),
              "marks": read_int("Marks: ", 0, 100)}
    try:
        students.insert_one(record)
        print("Student added.")
    except DuplicateKeyError:
        print("This student ID already exists.")

def view_students():
    print(f"{'ID':<8}{'Name':<16}{'Department':<12}{'Marks':>5}")
    for s in students.find().sort("studentId", ASCENDING):
        print(f"{s['studentId']:<8}{s['name']:<16}{s['department']:<12}{s['marks']:>5}")

def update_marks():
    sid = read_int("Student ID: ", 1, 999999)
    marks = read_int("New marks: ", 0, 100)
    result = students.update_one({"studentId": sid}, {"$set": {"marks": marks}})
    print("Marks updated." if result.matched_count else "Student not found.")

def delete_student():
    sid = read_int("Student ID: ", 1, 999999)
    result = students.delete_one({"studentId": sid})
    print("Student deleted." if result.deleted_count else "Student not found.")

def department_report():
    for r in students.aggregate([
            {"$group": {"_id": "$department", "average": {"$avg": "$marks"},
                        "count": {"$sum": 1}}},
            {"$sort": {"_id": 1}}]):
        print(f"{r['_id']}: {r['count']} student(s), average marks {r['average']:.2f}")

actions = {"1": add_student, "2": view_students, "3": update_marks,
           "4": delete_student, "5": department_report}

while True:
    print("\n1.Add  2.View  3.Update marks  4.Delete  5.Department report  6.Exit")
    choice = input("Choice: ").strip()
    if choice == "6":
        break
    actions.get(choice, lambda: print("Invalid choice."))()
client.close()
