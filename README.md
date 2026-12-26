# Hospital Management System (Oracle): database design

SEG2102 group assignment, Member 1 part: EER design, constraints and sequences. All data is fictional.

## Run order (Oracle APEX, SQL Workshop > SQL Scripts)
Upload and run each file in order.

| File | Purpose |
|---|---|
| sql/00_drop.sql | Reset (first-run errors are normal) |
| sql/01_sequences.sql | ID sequences |
| sql/02_tables.sql | Tables, PK, FK, UNIQUE, CHECK |
| sql/03_indexes_triggers.sql | Double-booking and past-date rules |
| sql/04_sample_data.sql | Fictional data |
| sql/05_constraint_tests.sql | Negative tests (run the same day as 04) |

## Diagram
![EER](diagrams/Hospital_EER.png)

## NoSQL (MongoDB)
`nosql/medical_records.js` is a MongoDB playground. Connect to a cluster with MongoDB for VS Code, then choose "MongoDB: Run All From Playground".
