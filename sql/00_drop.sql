-- Re-runnable cleanup. Errors on the very first run ("does not exist") are normal.
DROP TABLE prescription_items PURGE;
DROP TABLE prescriptions PURGE;
DROP TABLE medical_records PURGE;
DROP TABLE appointments PURGE;
DROP TABLE medications PURGE;
DROP TABLE doctors PURGE;
DROP TABLE patients PURGE;
DROP TABLE persons PURGE;
DROP SEQUENCE seq_person_id;
DROP SEQUENCE seq_appointment_id;
DROP SEQUENCE seq_record_id;
DROP SEQUENCE seq_prescription_id;
DROP SEQUENCE seq_medication_id;
