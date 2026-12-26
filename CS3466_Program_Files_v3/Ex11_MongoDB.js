// CS3466 Experiment 11: MongoDB (not SQL, so it cannot be imported into MySQL)
// Run with:  mongosh Ex11_MongoDB.js
db = db.getSiblingDB("dbms_lab_mongo");

print("\n=== 11.1 Create the database and insert documents ===");
print(db.students.drop());
print(db.students.insertMany([
  {
    studentId: 101,
    name: "Shiva",
    department: "MCA",
    city: "Chennai",
    marks: 88,
    skills: ["SQL", "Python"]
  },
  {
    studentId: 102,
    name: "Suresh",
    department: "IT",
    city: "Kanchipuram",
    marks: 72,
    skills: ["Java", "SQL"]
  },
  {
    studentId: 103,
    name: "Ravi",
    department: "MCA",
    city: "Chennai",
    marks: 91,
    skills: ["Python", "MongoDB"]
  },
  {
    studentId: 104,
    name: "Jeffrie",
    department: "Cyber Security",
    city: "Vellore",
    marks: 84,
    skills: ["Networking", "Security"]
  },
  {
    studentId: 105,
    name: "Jona",
    department: "IT",
    city: "Chennai",
    marks: 78,
    skills: ["JavaScript", "MongoDB"]
  }
]));

print("\n=== 11.2 Read all documents ===");
print(db.students.find().sort({ studentId: 1 }).toArray());

print("\n=== 11.3 Sort and limit documents ===");
print(db.students.find(
  {},
  { _id: 0, name: 1, marks: 1 }
).sort({ marks: -1 }).limit(2).toArray());

print("\n=== 11.4 Filter and projection ===");
print(db.students.find(
  { marks: { $gte: 80 } },
  { _id: 0, studentId: 1, name: 1, marks: 1 }
).sort({ marks: -1 }).toArray());

print("\n=== 11.5 Update a document ===");
print(db.students.updateOne(
  { studentId: 102 },
  { $set: { city: "Chennai", marks: 75 } }
));
print(db.students.findOne({ studentId: 102 }, { _id: 0 }));

print("\n=== 11.6 Delete a document ===");
print(db.students.deleteOne({ studentId: 104 }));

print("\n=== 11.7 Aggregation pipeline ===");
print(db.students.aggregate([
  { $group: {
      _id: "$department",
      averageMarks: { $avg: "$marks" },
      studentCount: { $sum: 1 }
  }},
  { $sort: { averageMarks: -1 } }
]).toArray());

print("\n=== 11.8 Create a compound index and check the query plan ===");
print(db.students.createIndex({ department: 1, marks: -1 }));
var plan = db.students.find(
  { department: "MCA", marks: { $gte: 80 } }
).explain("executionStats");
print(plan.queryPlanner.winningPlan.inputStage.indexName);
print(plan.executionStats.totalDocsExamined);
print(plan.executionStats.nReturned);

print("\n=== 11.9 Schema validation ===");
db.validated_students.drop();
print(db.createCollection("validated_students", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["studentId", "name", "marks"],
      properties: {
        studentId: { bsonType: "int" },
        name: { bsonType: "string" },
        marks: { bsonType: ["int", "double"], minimum: 0, maximum: 100 }
      }
    }
  }
}));
print(db.validated_students.insertOne({ studentId: 201, name: "Asha", marks: 82 }));
try {
  db.validated_students.insertOne({ studentId: 202, name: "Test", marks: 150 });
} catch (e) {
  print("Rejected: " + e.message);
}
