-- No double booking. CANCELLED rows index as all-NULL, so the slot becomes free again.
CREATE UNIQUE INDEX uq_doctor_slot ON appointments (
  CASE WHEN status <> 'CANCELLED' THEN doctor_id END,
  CASE WHEN status <> 'CANCELLED' THEN appt_datetime END);
CREATE UNIQUE INDEX uq_patient_slot ON appointments (
  CASE WHEN status <> 'CANCELLED' THEN patient_id END,
  CASE WHEN status <> 'CANCELLED' THEN appt_datetime END);

-- Foreign key indexes (the others are already covered by PK/UNIQUE indexes)
CREATE INDEX ix_appt_patient ON appointments (patient_id);
CREATE INDEX ix_appt_doctor  ON appointments (doctor_id);
CREATE INDEX ix_presc_record ON prescriptions (record_id);
CREATE INDEX ix_item_med     ON prescription_items (medication_id);

-- Oracle does not allow SYSDATE inside a CHECK constraint (ORA-02436),
-- so this trigger sets booked_at itself and ck_appt_not_past compares against it.
CREATE OR REPLACE TRIGGER trg_appt_booking
BEFORE INSERT OR UPDATE OF appt_datetime, booked_at ON appointments
FOR EACH ROW
DECLARE
  v_now DATE := CAST(SYSTIMESTAMP AT TIME ZONE 'Asia/Kuala_Lumpur' AS DATE);
BEGIN
  IF INSERTING THEN
    :NEW.booked_at := v_now;          -- users cannot back-date a booking
  ELSE
    :NEW.booked_at := :OLD.booked_at;
  END IF;

  IF (INSERTING OR :NEW.appt_datetime <> :OLD.appt_datetime)
     AND :NEW.appt_datetime <= v_now THEN
    RAISE_APPLICATION_ERROR(-20001, 'Appointment date cannot be in the past');
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_person_dob
BEFORE INSERT OR UPDATE OF date_of_birth ON persons
FOR EACH ROW
BEGIN
  IF :NEW.date_of_birth > SYSDATE THEN
    RAISE_APPLICATION_ERROR(-20002, 'Date of birth cannot be in the future');
  END IF;
END;
/
