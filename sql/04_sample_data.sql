-- All people and data below are FICTIONAL. Run once, after scripts 01-03.
-- The booking trigger is switched off briefly to load one historical (past) visit.
ALTER TRIGGER trg_appt_booking DISABLE;

DECLARE
  v_doc NUMBER; v_pat NUMBER; v_pat2 NUMBER;
  v_appt NUMBER; v_rec NUMBER; v_rx NUMBER; v_med NUMBER;
  v_tomorrow DATE := TRUNC(SYSDATE) + 1;
BEGIN
  INSERT INTO persons (national_id, full_name, date_of_birth, gender, phone, email)
  VALUES ('DEMO-D001','Dr. Aisyah Demo', DATE '1980-03-12','F','000-1001','aisyah@example.com')
  RETURNING person_id INTO v_doc;
  INSERT INTO doctors VALUES (v_doc, 'LIC-0001', 'General Medicine', DATE '2015-01-05');

  INSERT INTO persons (national_id, full_name, date_of_birth, gender, phone, email)
  VALUES ('DEMO-P001','Tan Demo', DATE '1995-07-21','M','000-2001','tan@example.com')
  RETURNING person_id INTO v_pat;
  INSERT INTO patients (patient_id, blood_type, emergency_contact) VALUES (v_pat,'O+','000-3001');

  INSERT INTO persons (national_id, full_name, date_of_birth, gender, phone, email)
  VALUES ('DEMO-P002','Kumar Demo', DATE '1988-11-02','M','000-2002','kumar@example.com')
  RETURNING person_id INTO v_pat2;
  INSERT INTO patients (patient_id, blood_type, emergency_contact) VALUES (v_pat2,'A+','000-3002');

  -- historical visit
  INSERT INTO appointments (patient_id, doctor_id, appt_datetime, booked_at, status, reason)
  VALUES (v_pat, v_doc, TRUNC(SYSDATE) - 7 + 10/24, TRUNC(SYSDATE) - 14, 'COMPLETED', 'Fever')
  RETURNING appointment_id INTO v_appt;

  INSERT INTO medical_records (appointment_id, diagnosis, clinical_notes)
  VALUES (v_appt, 'Viral fever', 'Rest and fluids')
  RETURNING record_id INTO v_rec;

  INSERT INTO medications (med_name, strength) VALUES ('Paracetamol','500 mg')
  RETURNING medication_id INTO v_med;
  INSERT INTO prescriptions (record_id) VALUES (v_rec) RETURNING prescription_id INTO v_rx;
  INSERT INTO prescription_items VALUES (v_rx, v_med, '1 tablet', 3, 5);

  -- upcoming visit
  INSERT INTO appointments (patient_id, doctor_id, appt_datetime, booked_at, reason)
  VALUES (v_pat2, v_doc, v_tomorrow + 9/24, SYSDATE, 'Check-up');
  COMMIT;
END;
/

ALTER TRIGGER trg_appt_booking ENABLE;
