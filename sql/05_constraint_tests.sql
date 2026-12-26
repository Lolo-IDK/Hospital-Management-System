-- Each statement is deliberately wrong. PASS = Oracle rejected it with the expected error.

DECLARE
  PROCEDURE expect_error(p_test VARCHAR2, p_code NUMBER, p_sql VARCHAR2) IS
  BEGIN
    SAVEPOINT before_test;
    EXECUTE IMMEDIATE p_sql;
    ROLLBACK TO before_test;
    DBMS_OUTPUT.PUT_LINE('FAIL  ' || p_test || ' (statement was accepted)');
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK TO before_test;
      DBMS_OUTPUT.PUT_LINE(CASE WHEN SQLCODE = p_code THEN 'PASS  ' ELSE 'CHECK ' END
                           || p_test || ' -> ' || SQLERRM);
  END;
BEGIN
  expect_error('T1 past appointment', -20001,
    q'[INSERT INTO appointments (patient_id, doctor_id, appt_datetime)
       SELECT patient_id, doctor_id, TRUNC(SYSDATE) - 1 + 10/24
       FROM appointments WHERE status = 'SCHEDULED']');
  expect_error('T2 doctor double booking', -1,
    q'[INSERT INTO appointments (patient_id, doctor_id, appt_datetime)
       SELECT (SELECT person_id FROM persons WHERE national_id = 'DEMO-P001'),
              doctor_id, appt_datetime
       FROM appointments WHERE status = 'SCHEDULED']');
  expect_error('T3 invalid time slot', -2290,
    q'[INSERT INTO appointments (patient_id, doctor_id, appt_datetime)
       SELECT patient_id, doctor_id, TRUNC(SYSDATE) + 3 + 10/24 + 17/1440
       FROM appointments WHERE status = 'SCHEDULED']');
  expect_error('T4 unknown patient', -2291,
    q'[INSERT INTO appointments (patient_id, doctor_id, appt_datetime)
       SELECT 999999, doctor_id, TRUNC(SYSDATE) + 3 + 10/24 FROM doctors]');
  expect_error('T5 delete patient with history', -2292,
    q'[DELETE FROM patients WHERE patient_id =
       (SELECT person_id FROM persons WHERE national_id = 'DEMO-P001')]');
  expect_error('T6 second record for one visit', -1,
    q'[INSERT INTO medical_records (appointment_id, diagnosis)
       SELECT appointment_id, 'Duplicate' FROM medical_records]');
  expect_error('T7 invalid blood type', -2290,
    q'[UPDATE patients SET blood_type = 'Z+']');
  expect_error('T8 duplicate national ID', -1,
    q'[INSERT INTO persons (national_id, full_name, date_of_birth, gender, phone)
       VALUES ('DEMO-P001','Copy', DATE '2000-01-01','M','000')]');
  expect_error('T9 excessive dosage frequency', -2290,
    q'[UPDATE prescription_items SET times_per_day = 20]');
  expect_error('T10 future date of birth', -20002,
    q'[UPDATE persons SET date_of_birth = SYSDATE + 30]');
END;
/
