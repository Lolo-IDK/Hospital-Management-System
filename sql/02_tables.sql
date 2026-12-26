-- PERSONS: superclass. PATIENTS and DOCTORS are its subclasses (overlapping, total).
CREATE TABLE persons (
  person_id     NUMBER(10)     DEFAULT ON NULL seq_person_id.NEXTVAL,
  national_id   VARCHAR2(20)   NOT NULL,
  full_name     VARCHAR2(100)  NOT NULL,
  date_of_birth DATE           NOT NULL,
  gender        CHAR(1)        NOT NULL,
  phone         VARCHAR2(20)   NOT NULL,
  email         VARCHAR2(100),
  CONSTRAINT pk_persons           PRIMARY KEY (person_id),
  CONSTRAINT uq_persons_national  UNIQUE (national_id),
  CONSTRAINT uq_persons_email     UNIQUE (email),
  CONSTRAINT ck_persons_gender    CHECK (gender IN ('M','F')),
  CONSTRAINT ck_persons_dob       CHECK (date_of_birth >= DATE '1900-01-01'),
  CONSTRAINT ck_persons_email     CHECK (email LIKE '%_@_%._%')
);

CREATE TABLE patients (
  patient_id        NUMBER(10),
  blood_type        VARCHAR2(3),
  emergency_contact VARCHAR2(20)  NOT NULL,
  registered_on     DATE          DEFAULT SYSDATE NOT NULL,
  CONSTRAINT pk_patients        PRIMARY KEY (patient_id),
  CONSTRAINT fk_patients_person FOREIGN KEY (patient_id) REFERENCES persons (person_id),
  CONSTRAINT ck_patients_blood  CHECK (blood_type IN ('A+','A-','B+','B-','AB+','AB-','O+','O-'))
);

CREATE TABLE doctors (
  doctor_id  NUMBER(10),
  licence_no VARCHAR2(20)  NOT NULL,
  specialty  VARCHAR2(60)  NOT NULL,
  hired_on   DATE          NOT NULL,
  CONSTRAINT pk_doctors         PRIMARY KEY (doctor_id),
  CONSTRAINT fk_doctors_person  FOREIGN KEY (doctor_id) REFERENCES persons (person_id),
  CONSTRAINT uq_doctors_licence UNIQUE (licence_no)
);

CREATE TABLE appointments (
  appointment_id NUMBER(10)    DEFAULT ON NULL seq_appointment_id.NEXTVAL,
  patient_id     NUMBER(10)    NOT NULL,
  doctor_id      NUMBER(10)    NOT NULL,
  appt_datetime  DATE          NOT NULL,
  booked_at      DATE          DEFAULT SYSDATE NOT NULL,
  status         VARCHAR2(10)  DEFAULT 'SCHEDULED' NOT NULL,
  reason         VARCHAR2(200),
  CONSTRAINT pk_appointments   PRIMARY KEY (appointment_id),
  CONSTRAINT fk_appt_patient   FOREIGN KEY (patient_id) REFERENCES patients (patient_id),
  CONSTRAINT fk_appt_doctor    FOREIGN KEY (doctor_id)  REFERENCES doctors (doctor_id),
  CONSTRAINT ck_appt_status    CHECK (status IN ('SCHEDULED','COMPLETED','CANCELLED','NO_SHOW')),
  CONSTRAINT ck_appt_not_past  CHECK (appt_datetime > booked_at),
  CONSTRAINT ck_appt_slot      CHECK (appt_datetime = TRUNC(appt_datetime,'HH24')
                                   OR appt_datetime = TRUNC(appt_datetime,'HH24') + 30/1440),
  CONSTRAINT ck_appt_not_self  CHECK (patient_id <> doctor_id)
);

-- Patient and doctor are NOT repeated here: they follow from appointment_id (3NF).
CREATE TABLE medical_records (
  record_id      NUMBER(10)     DEFAULT ON NULL seq_record_id.NEXTVAL,
  appointment_id NUMBER(10)     NOT NULL,
  diagnosis      VARCHAR2(500)  NOT NULL,
  clinical_notes VARCHAR2(4000),
  recorded_at    DATE           DEFAULT SYSDATE NOT NULL,
  CONSTRAINT pk_medical_records PRIMARY KEY (record_id),
  CONSTRAINT uq_record_appt     UNIQUE (appointment_id),
  CONSTRAINT fk_record_appt     FOREIGN KEY (appointment_id) REFERENCES appointments (appointment_id)
);

CREATE TABLE medications (
  medication_id NUMBER(10)    DEFAULT ON NULL seq_medication_id.NEXTVAL,
  med_name      VARCHAR2(80)  NOT NULL,
  strength      VARCHAR2(30)  NOT NULL,
  CONSTRAINT pk_medications PRIMARY KEY (medication_id),
  CONSTRAINT uq_medication  UNIQUE (med_name, strength)
);

CREATE TABLE prescriptions (
  prescription_id NUMBER(10)  DEFAULT ON NULL seq_prescription_id.NEXTVAL,
  record_id       NUMBER(10)  NOT NULL,
  issued_on       DATE        DEFAULT SYSDATE NOT NULL,
  CONSTRAINT pk_prescriptions    PRIMARY KEY (prescription_id),
  CONSTRAINT fk_presc_record     FOREIGN KEY (record_id) REFERENCES medical_records (record_id)
);

CREATE TABLE prescription_items (
  prescription_id NUMBER(10),
  medication_id   NUMBER(10),
  dosage          VARCHAR2(40)  NOT NULL,
  times_per_day   NUMBER(2)     NOT NULL,
  duration_days   NUMBER(3)     NOT NULL,
  CONSTRAINT pk_prescription_items PRIMARY KEY (prescription_id, medication_id),
  CONSTRAINT fk_item_presc FOREIGN KEY (prescription_id)
             REFERENCES prescriptions (prescription_id) ON DELETE CASCADE,
  CONSTRAINT fk_item_med   FOREIGN KEY (medication_id) REFERENCES medications (medication_id),
  CONSTRAINT ck_item_freq  CHECK (times_per_day BETWEEN 1 AND 6),
  CONSTRAINT ck_item_days  CHECK (duration_days BETWEEN 1 AND 90)
);
