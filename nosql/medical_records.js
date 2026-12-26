// MongoDB (mongosh) version of the medical records. All data is fictional.
// Re-running is safe: the collection is dropped first.
use('hospital_nosql');
db.medical_records.drop();

// Integrity: the validator plays the role of NOT NULL and CHECK constraints
db.createCollection('medical_records', {
  validator: { $jsonSchema: {
    bsonType: 'object',
    required: ['appointment_id', 'patient_id', 'diagnosis', 'recorded_at'],
    properties: {
      appointment_id: { bsonType: 'number' },
      patient_id:     { bsonType: 'number' },
      diagnosis:      { bsonType: 'string', maxLength: 500 },
      recorded_at:    { bsonType: 'date' },
      prescriptions:  { bsonType: 'array', items: {
        bsonType: 'object',
        required: ['medication', 'times_per_day', 'duration_days'],
        properties: {
          medication:    { bsonType: 'string' },
          times_per_day: { bsonType: 'number', minimum: 1, maximum: 6 },
          duration_days: { bsonType: 'number', minimum: 1, maximum: 90 }
        }
      }}
    }
  }}
});

// One record per appointment
db.medical_records.createIndex({ appointment_id: 1 }, { unique: true });

const good = {
  appointment_id: 5000, patient_id: 1001, diagnosis: 'Viral fever', recorded_at: new Date(),
  prescriptions: [{ medication: 'Paracetamol 500 mg', times_per_day: 3, duration_days: 5 }]
};
db.medical_records.insertOne(good);

function expectReject(name, doc) {
  try {
    db.medical_records.insertOne(doc);
    print('FAIL  ' + name);
  } catch (e) {
    print('PASS  ' + name + ' -> error ' + e.code);
  }
}

expectReject('missing diagnosis', { appointment_id: 5001, patient_id: 1002, recorded_at: new Date() });
expectReject('dosage frequency of 20', { appointment_id: 5002, patient_id: 1002, diagnosis: 'Test',
  recorded_at: new Date(), prescriptions: [{ medication: 'X', times_per_day: 20, duration_days: 5 }] });
expectReject('duplicate appointment', { appointment_id: 5000, patient_id: 1001,
  diagnosis: 'Duplicate', recorded_at: new Date() });

// Privacy: a projection that hides the diagnosis (not a substitute for user roles)
printjson(db.medical_records.find({}, { _id: 0, diagnosis: 0 }).toArray());
