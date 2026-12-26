--as SYS
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS CONTAINER_NAME
FROM DUAL;

CREATE TABLESPACE MEDICAL_TS
DATAFILE 'medical_ts01.dbf'
SIZE 100M
AUTOEXTEND ON
NEXT 10M
MAXSIZE 1G;


CREATE USER MEDICAL_CENTER
IDENTIFIED BY "Medical2026!"
DEFAULT TABLESPACE MEDICAL_TS
TEMPORARY TABLESPACE TEMP
QUOTA UNLIMITED ON MEDICAL_TS;



GRANT CREATE SESSION,
      CREATE TABLE,
      CREATE VIEW,
      CREATE SEQUENCE,
      CREATE PROCEDURE,
      CREATE TRIGGER
TO MEDICAL_CENTER;


--as MEDICAL_CENTER


CREATE TABLE department (
    id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR2(100) NOT NULL,
    location VARCHAR2(100)
);


CREATE TABLE patient (
    id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR2(50) NOT NULL,
    surname VARCHAR2(50) NOT NULL,
    cnp VARCHAR2(13) UNIQUE NOT NULL,
    phone_number VARCHAR2(20),
    address VARCHAR2(200)
);

CREATE TABLE doctor (
    id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR2(50) NOT NULL,
    surname VARCHAR2(50) NOT NULL,
    department_id NUMBER,
    university_degree VARCHAR2(100),
    rating NUMBER(2,1) CHECK (rating BETWEEN 0 AND 5),
    working_hours VARCHAR2(50),
    working_days VARCHAR2(100),
    picture BLOB,
    procedures_done VARCHAR2(500),
    CONSTRAINT fk_doctor_department
        FOREIGN KEY (department_id) REFERENCES department(id)
);


CREATE TABLE diagnostic (
    id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    patient_id NUMBER NOT NULL,
    doctor_id NUMBER NOT NULL,
    diagnostic_name VARCHAR2(200) NOT NULL,
    prescription BLOB,
    diagnostic_date DATE DEFAULT SYSDATE,
    CONSTRAINT fk_diagnostic_patient
        FOREIGN KEY (patient_id) REFERENCES patient(id),
    CONSTRAINT fk_diagnostic_doctor
        FOREIGN KEY (doctor_id) REFERENCES doctor(id)
);



CREATE TABLE receptionist (
    id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR2(50) NOT NULL,
    surname VARCHAR2(50) NOT NULL,
    desk_nr NUMBER UNIQUE,
    working_hours VARCHAR2(50),
    working_days VARCHAR2(100),
    picture BLOB
);


CREATE TABLE appointment (
    id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    patient_id NUMBER NOT NULL,
    doctor_id NUMBER NOT NULL,
    receptionist_id NUMBER,
    date_of_appointment DATE NOT NULL,
    date_requested DATE DEFAULT SYSDATE,
    comments VARCHAR2(1000),
    status VARCHAR2(30)
        CHECK (status IN ('Pending', 'Confirmed', 'Completed', 'Cancelled')),
    CONSTRAINT fk_appointment_patient
        FOREIGN KEY (patient_id) REFERENCES patient(id),
    CONSTRAINT fk_appointment_doctor
        FOREIGN KEY (doctor_id) REFERENCES doctor(id),
    CONSTRAINT fk_appointment_receptionist
        FOREIGN KEY (receptionist_id) REFERENCES receptionist(id)
);




CREATE TABLE nurse (
    id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR2(50) NOT NULL,
    surname VARCHAR2(50) NOT NULL,
    working_hours VARCHAR2(50),
    working_days VARCHAR2(100),
    picture BLOB
);

CREATE TABLE nurse_to_doctor (
    id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    doctor_id NUMBER NOT NULL,
    nurse_id NUMBER NOT NULL,
    work_days VARCHAR2(100),
    CONSTRAINT fk_ntd_doctor
        FOREIGN KEY (doctor_id) REFERENCES doctor(id),
    CONSTRAINT fk_ntd_nurse
        FOREIGN KEY (nurse_id) REFERENCES nurse(id),
    CONSTRAINT uq_nurse_doctor UNIQUE (doctor_id, nurse_id)
);



INSERT INTO department (name, location) VALUES ('Cardiology', 'Floor 1');
INSERT INTO department (name, location) VALUES ('Neurology', 'Floor 2');
INSERT INTO department (name, location) VALUES ('Pediatrics', 'Floor 1');
INSERT INTO department (name, location) VALUES ('Dermatology', 'Floor 3');
INSERT INTO department (name, location) VALUES ('Orthopedics', 'Floor 2');
INSERT INTO department (name, location) VALUES ('Ophthalmology', 'Floor 3');
INSERT INTO department (name, location) VALUES ('Oncology', 'Floor 4');
INSERT INTO department (name, location) VALUES ('Gynecology', 'Floor 2');
INSERT INTO department (name, location) VALUES ('Urology', 'Floor 3');
INSERT INTO department (name, location) VALUES ('Radiology', 'Floor 1');




INSERT INTO patient (name, surname, cnp, phone_number, address)
    VALUES ('Andrei', 'Popescu', '1960101123451', '0722000001', 'Craiova, Str Doctor Stefan Berceanu nr 12');
INSERT INTO patient (name, surname, cnp, phone_number, address)
    VALUES ('Maria', 'Ionescu', '2960202123452', '0722000002', 'Bucuresti, Str Calea Calarsi nr 12');
INSERT INTO patient (name, surname, cnp, phone_number, address)
    VALUES ('Mihai', 'Georgescu', '1960303123453', '0722000003', 'Pitesti, Bvd Iuliu Maniu nr 69');
INSERT INTO patient (name, surname, cnp, phone_number, address)
    VALUES ('Elena', 'Dumitru', '2960404123454', '0722000004', 'Craiova, Calea Unirii nr 4');
INSERT INTO patient (name, surname, cnp, phone_number, address)
    VALUES ('Alexandru', 'Stan', '1960505123455', '0722000005', 'Slatina, Bvd Uverturii nr 15');
INSERT INTO patient (name, surname, cnp, phone_number, address)
    VALUES ('Ioana', 'Marin', '2960606123456', '0722000006', 'Bucuresti, Calea Victoriei nr 16');
INSERT INTO patient (name, surname, cnp, phone_number, address)
    VALUES ('Vlad', 'Tudor', '1960707123457', '0722000007', 'Craiova, Calae Bucuresti nr 78');
INSERT INTO patient (name, surname, cnp, phone_number, address)
    VALUES ('Ana', 'Radu', '2960808123458', '0722000008', 'Pitesti, Strada Traian nr 54');
INSERT INTO patient (name, surname, cnp, phone_number, address)
    VALUES ('Cristian', 'Matei', '1960909123459', '0722000009', 'Slatina, Aleea Independentei nr 9');
INSERT INTO patient (name, surname, cnp, phone_number, address)
    VALUES ('Gabriela', 'Ilie', '2961010123460', '0722000010', 'Craiova, Bvd Sisesti nr 5');




INSERT INTO doctor (name, surname, department_id, university_degree, rating, working_hours, working_days, picture, procedures_done)
VALUES ('Ion', 'Marinescu', 1, 'Senior Physician', 4.8, '08:00-16:00', 'Mon-Fri', EMPTY_BLOB(), 'Echocardiography, ECG, Cardiology Consultation');
INSERT INTO doctor (name, surname, department_id, university_degree, rating, working_hours, working_days, picture, procedures_done)
VALUES ('Elena', 'Vasilescu', 2, 'Specialist Physician', 4.7, '09:00-17:00', 'Mon-Fri', EMPTY_BLOB(), 'EEG, Neurology Consultation, Electromyography');
INSERT INTO doctor (name, surname, department_id, university_degree, rating, working_hours, working_days, picture, procedures_done)
VALUES ('Mihai', 'Dobre', 3, 'Senior Physician', 4.9, '08:00-14:00', 'Mon-Thu', EMPTY_BLOB(), 'Pediatric Consultation, Vaccination, Development Monitoring');
INSERT INTO doctor (name, surname, department_id, university_degree, rating, working_hours, working_days, picture, procedures_done)
VALUES ('Ana', 'Stanescu', 4, 'Attending Physician', 4.5, '10:00-18:00', 'Tue-Sat', EMPTY_BLOB(), 'Dermoscopy, Skin Biopsy, Dermatology Consultation');
INSERT INTO doctor (name, surname, department_id, university_degree, rating, working_hours, working_days, picture, procedures_done)
VALUES ('Radu', 'Constantin', 5, 'Senior Physician', 4.6, '08:00-16:00', 'Mon-Fri', EMPTY_BLOB(), 'X-ray, Fracture Immobilization, Orthopedic Consultation');
INSERT INTO doctor (name, surname, department_id, university_degree, rating, working_hours, working_days, picture, procedures_done)
VALUES ('Laura', 'Enache', 6, 'Specialist Physician', 4.8, '09:00-15:00', 'Mon-Fri', EMPTY_BLOB(), 'Ophthalmology Consultation, Tonometry, Fundus Examination');
INSERT INTO doctor (name, surname, department_id, university_degree, rating, working_hours, working_days, picture, procedures_done)
VALUES ('Paul', 'Nistor', 7, 'Attending Physician', 4.9, '08:00-16:00', 'Mon-Fri', EMPTY_BLOB(), 'Biopsy, Chemotherapy, Oncology Consultation');
INSERT INTO doctor (name, surname, department_id, university_degree, rating, working_hours, working_days, picture, procedures_done)
VALUES ('Diana', 'Petrescu', 8, 'Specialist Physician', 4.7, '08:00-14:00', 'Mon-Thu', EMPTY_BLOB(), 'Gynecological Ultrasound, Colposcopy, Gynecology Consultation');
INSERT INTO doctor (name, surname, department_id, university_degree, rating, working_hours, working_days, picture, procedures_done)
VALUES ('George', 'Ilinca', 9, 'Attending Physician', 4.4, '10:00-18:00', 'Tue-Sat', EMPTY_BLOB(), 'Renal Ultrasound, Cystoscopy, Urology Consultation');
INSERT INTO doctor (name, surname, department_id, university_degree, rating, working_hours, working_days, picture, procedures_done)
VALUES ('Simona', 'Preda', 10, 'Specialist Physician', 4.6, '08:00-16:00', 'Mon-Fri', EMPTY_BLOB(), 'X-ray, CT Scan, MRI, Medical Imaging Interpretation');




INSERT INTO diagnostic (patient_id, doctor_id, diagnostic_name, prescription, diagnostic_date)
VALUES (1, 1, 'Arterial Hypertension', EMPTY_BLOB(), DATE '2026-01-10');
INSERT INTO diagnostic (patient_id, doctor_id, diagnostic_name, prescription, diagnostic_date)
VALUES (2, 2, 'Migraine', EMPTY_BLOB(), DATE '2026-01-12');
INSERT INTO diagnostic (patient_id, doctor_id, diagnostic_name, prescription, diagnostic_date)
VALUES (3, 3, 'Respiratory Tract Infection', EMPTY_BLOB(), DATE '2026-01-15');
INSERT INTO diagnostic (patient_id, doctor_id, diagnostic_name, prescription, diagnostic_date)
VALUES (4, 4, 'Dermatitis', EMPTY_BLOB(), DATE '2026-01-18');
INSERT INTO diagnostic (patient_id, doctor_id, diagnostic_name, prescription, diagnostic_date)
VALUES (5, 5, 'Minor Fracture', EMPTY_BLOB(), DATE '2026-01-20');
INSERT INTO diagnostic (patient_id, doctor_id, diagnostic_name, prescription, diagnostic_date)
VALUES (6, 6, 'Conjunctivitis', EMPTY_BLOB(), DATE '2026-01-22');
INSERT INTO diagnostic (patient_id, doctor_id, diagnostic_name, prescription, diagnostic_date)
VALUES (7, 7, 'Anemia', EMPTY_BLOB(), DATE '2026-01-25');
INSERT INTO diagnostic (patient_id, doctor_id, diagnostic_name, prescription, diagnostic_date)
VALUES (8, 8, 'Ovarian Cyst', EMPTY_BLOB(), DATE '2026-01-28');
INSERT INTO diagnostic (patient_id, doctor_id, diagnostic_name, prescription, diagnostic_date)
VALUES (9, 9, 'Urinary Tract Infection', EMPTY_BLOB(), DATE '2026-02-01');
INSERT INTO diagnostic (patient_id, doctor_id, diagnostic_name, prescription, diagnostic_date)
VALUES (10, 10, 'Radiological Examination', EMPTY_BLOB(), DATE '2026-02-05');





INSERT INTO receptionist (name, surname, desk_nr, working_hours, working_days, picture)
    VALUES ('Alina', 'Munteanu', 1, '08:00-16:00', 'Mon-Fri', EMPTY_BLOB());
INSERT INTO receptionist (name, surname, desk_nr, working_hours, working_days, picture)
    VALUES ('Bogdan', 'Serban', 2, '09:00-17:00', 'Mon-Fri', EMPTY_BLOB());
INSERT INTO receptionist (name, surname, desk_nr, working_hours, working_days, picture)
    VALUES ('Carmen', 'Toma', 3, '08:00-16:00', 'Mon-Fri', EMPTY_BLOB());
INSERT INTO receptionist (name, surname, desk_nr, working_hours, working_days, picture)
    VALUES ('Daniel', 'Voicu', 4, '10:00-18:00', 'Tue-Sat', EMPTY_BLOB());
INSERT INTO receptionist (name, surname, desk_nr, working_hours, working_days, picture)
    VALUES ('Elisa', 'Moldovan', 5, '08:00-14:00', 'Mon-Thu', EMPTY_BLOB());
INSERT INTO receptionist (name, surname, desk_nr, working_hours, working_days, picture)
    VALUES ('Florin', 'Rusu', 6, '09:00-17:00', 'Mon-Fri', EMPTY_BLOB());
INSERT INTO receptionist (name, surname, desk_nr, working_hours, working_days, picture)
    VALUES ('Irina', 'Lazar', 7, '08:00-16:00', 'Mon-Fri', EMPTY_BLOB());
INSERT INTO receptionist (name, surname, desk_nr, working_hours, working_days, picture)
    VALUES ('Cosmin', 'Barbu', 8, '10:00-18:00', 'Tue-Sat', EMPTY_BLOB());
INSERT INTO receptionist (name, surname, desk_nr, working_hours, working_days, picture)
    VALUES ('Monica', 'Oprea', 9, '08:00-16:00', 'Mon-Fri', EMPTY_BLOB());
INSERT INTO receptionist (name, surname, desk_nr, working_hours, working_days, picture)
    VALUES ('Stefan', 'Dima', 10, '09:00-17:00', 'Mon-Fri', EMPTY_BLOB());





INSERT INTO appointment (patient_id, doctor_id, receptionist_id, date_of_appointment, date_requested, comments, status)
VALUES (1, 1, 1, DATE '2027-01-05', DATE '2026-12-20', 'Routine check-up', 'Confirmed');
INSERT INTO appointment (patient_id, doctor_id, receptionist_id, date_of_appointment, date_requested, comments, status)
VALUES (2, 2, 2, DATE '2027-01-06', DATE '2026-12-21', 'Neurology consultation', 'Confirmed');
INSERT INTO appointment (patient_id, doctor_id, receptionist_id, date_of_appointment, date_requested, comments, status)
VALUES (3, 3, 3, DATE '2027-01-07', DATE '2026-12-22', 'Pediatric consultation', 'Pending');
INSERT INTO appointment (patient_id, doctor_id, receptionist_id, date_of_appointment, date_requested, comments, status)
VALUES (4, 4, 4, DATE '2027-01-08', DATE '2026-12-22', 'Dermatology follow-up', 'Confirmed');
INSERT INTO appointment (patient_id, doctor_id, receptionist_id, date_of_appointment, date_requested, comments, status)
VALUES (5, 5, 5, DATE '2027-01-09', DATE '2026-12-23', 'Orthopedic follow-up', 'Pending');
INSERT INTO appointment (patient_id, doctor_id, receptionist_id, date_of_appointment, date_requested, comments, status)
VALUES (6, 6, 6, DATE '2027-01-10', DATE '2026-12-23', 'Ophthalmology consultation', 'Confirmed');
INSERT INTO appointment (patient_id, doctor_id, receptionist_id, date_of_appointment, date_requested, comments, status)
VALUES (7, 7, 7, DATE '2027-01-11', DATE '2026-12-24', 'Oncology consultation', 'Pending');
INSERT INTO appointment (patient_id, doctor_id, receptionist_id, date_of_appointment, date_requested, comments, status)
VALUES (8, 8, 8, DATE '2027-01-12', DATE '2026-12-24', 'Gynecology follow-up', 'Confirmed');
INSERT INTO appointment (patient_id, doctor_id, receptionist_id, date_of_appointment, date_requested, comments, status)
VALUES (9, 9, 9, DATE '2027-01-13', DATE '2026-12-24', 'Urology consultation', 'Pending');
INSERT INTO appointment (patient_id, doctor_id, receptionist_id, date_of_appointment, date_requested, comments, status)
VALUES (10, 10, 10, DATE '2027-01-14', DATE '2026-12-25', 'Radiology examination', 'Confirmed');




INSERT INTO nurse (name, surname, working_hours, working_days, picture)
    VALUES ('Mihaela', 'Dumitrescu', '08:00-16:00', 'Mon-Fri', EMPTY_BLOB());
INSERT INTO nurse (name, surname, working_hours, working_days, picture)
    VALUES ('Adrian', 'Popa', '09:00-17:00', 'Mon-Fri', EMPTY_BLOB());
INSERT INTO nurse (name, surname, working_hours, working_days, picture)
    VALUES ('Laura', 'Iancu', '08:00-16:00', 'Mon-Fri', EMPTY_BLOB());
INSERT INTO nurse (name, surname, working_hours, working_days, picture)
    VALUES ('Oana', 'Vlad', '10:00-18:00', 'Tue-Sat', EMPTY_BLOB());
INSERT INTO nurse (name, surname, working_hours, working_days, picture)
    VALUES ('Marius', 'Petre', '08:00-14:00', 'Mon-Thu', EMPTY_BLOB());
INSERT INTO nurse (name, surname, working_hours, working_days, picture)
    VALUES ('Roxana', 'Dinu', '09:00-17:00', 'Mon-Fri', EMPTY_BLOB());
INSERT INTO nurse (name, surname, working_hours, working_days, picture)
    VALUES ('Florentina', 'Matei', '08:00-16:00', 'Mon-Fri', EMPTY_BLOB());
INSERT INTO nurse (name, surname, working_hours, working_days, picture)
    VALUES ('Victor', 'Ilie', '10:00-18:00', 'Tue-Sat', EMPTY_BLOB());
INSERT INTO nurse (name, surname, working_hours, working_days, picture)
    VALUES ('Diana', 'Tudor', '08:00-16:00', 'Mon-Fri', EMPTY_BLOB());
INSERT INTO nurse (name, surname, working_hours, working_days, picture)
    VALUES ('Sorin', 'Enache', '09:00-17:00', 'Mon-Fri', EMPTY_BLOB());



INSERT INTO nurse_to_doctor (doctor_id, nurse_id, work_days) VALUES (1, 1, 'Mon-Fri');
INSERT INTO nurse_to_doctor (doctor_id, nurse_id, work_days) VALUES (2, 2, 'Mon-Fri');
INSERT INTO nurse_to_doctor (doctor_id, nurse_id, work_days) VALUES (3, 3, 'Mon-Thu');
INSERT INTO nurse_to_doctor (doctor_id, nurse_id, work_days) VALUES (4, 4, 'Tue-Sat');
INSERT INTO nurse_to_doctor (doctor_id, nurse_id, work_days) VALUES (5, 5, 'Mon-Fri');
INSERT INTO nurse_to_doctor (doctor_id, nurse_id, work_days) VALUES (6, 6, 'Mon-Fri');
INSERT INTO nurse_to_doctor (doctor_id, nurse_id, work_days) VALUES (7, 7, 'Mon-Fri');
INSERT INTO nurse_to_doctor (doctor_id, nurse_id, work_days) VALUES (8, 8, 'Tue-Sat');
INSERT INTO nurse_to_doctor (doctor_id, nurse_id, work_days) VALUES (9, 9, 'Mon-Fri');
INSERT INTO nurse_to_doctor (doctor_id, nurse_id, work_days) VALUES (10, 10, 'Mon-Fri');


COMMIT;

