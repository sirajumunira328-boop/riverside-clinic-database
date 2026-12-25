-- Riverside Physical Therapy Clinic | Sirajum Munira
-- Run once in the project database. All names, addresses and charges are fictional.
BEGIN;
CREATE SCHEMA riverside_clinic;
SET LOCAL search_path TO riverside_clinic;

CREATE TABLE Patient (
    PatientID integer PRIMARY KEY,
    FirstName varchar(60) NOT NULL,
    LastName varchar(60) NOT NULL,
    StreetAddress varchar(120) NOT NULL,
    City varchar(60) NOT NULL,
    State char(2) NOT NULL,
    ZipCode varchar(10) NOT NULL
);
CREATE TABLE Therapist (
    TherapistID integer PRIMARY KEY,
    FirstName varchar(60) NOT NULL,
    LastName varchar(60) NOT NULL,
    LicenseNumber varchar(30) NOT NULL UNIQUE
);
CREATE TABLE Treatment (
    TreatmentID integer PRIMARY KEY,
    TreatmentName varchar(100) NOT NULL UNIQUE,
    StandardFee numeric(8,2) NOT NULL CHECK (StandardFee >= 0)
);
CREATE TABLE Aide (
    AideID integer PRIMARY KEY,
    FirstName varchar(60) NOT NULL,
    LastName varchar(60) NOT NULL
);
CREATE TABLE Visit (
    VisitID integer PRIMARY KEY,
    PatientID integer NOT NULL REFERENCES Patient,
    VisitDate date NOT NULL,
    TimeIn time NOT NULL,
    TimeOut time NOT NULL CHECK (TimeOut > TimeIn),
    VisitType varchar(12) NOT NULL CHECK (VisitType IN ('Clinic','Telehealth')),
    IsSelfPay boolean NOT NULL
);
CREATE TABLE VisitTreatment (
    VisitTreatmentID integer PRIMARY KEY,
    VisitID integer NOT NULL REFERENCES Visit,
    TreatmentID integer NOT NULL REFERENCES Treatment,
    TherapistID integer NOT NULL REFERENCES Therapist,
    ChargedFee numeric(8,2) NOT NULL CHECK (ChargedFee >= 0)
);
CREATE TABLE AideAssignment (
    AssignmentID integer PRIMARY KEY,
    VisitID integer NOT NULL REFERENCES Visit,
    AideID integer NOT NULL REFERENCES Aide,
    StartTime time NOT NULL,
    EndTime time NOT NULL CHECK (EndTime > StartTime)
);

INSERT INTO Patient VALUES
    (1,'Elena','Rivera','10 Example Lane','Danbury','CT','06810'),
    (2,'Asha','Roy','12 Example Lane','Danbury','CT','06810'),
    (3,'Evan','Cole','14 Example Lane','New Milford','CT','06776');
INSERT INTO Therapist VALUES
    (1,'Nora','Lane','TEST-PT-01'), (2,'Sam','Park','TEST-PT-02');
INSERT INTO Aide VALUES (1,'Maya','Lee'), (2,'Owen','Reed');
INSERT INTO Treatment VALUES
    (7,'Therapeutic exercise',60), (8,'Ultrasound therapy',40),
    (9,'Cold compression',25), (10,'Home exercise review',35);
-- Rivera exhausts coverage after visit 100. Roy has a separate November invoice.
INSERT INTO Visit VALUES
    (100,1,'2026-11-02','09:00','09:40','Clinic',false),
    (101,1,'2026-11-09','10:00','11:00','Clinic',true),
    (102,1,'2026-11-16','10:00','10:20','Telehealth',true),
    (103,2,'2026-11-16','11:00','11:40','Clinic',true),
    (104,1,'2026-12-01','09:00','09:20','Telehealth',true);
INSERT INTO VisitTreatment VALUES
    (1,100,7,1,60), (2,101,7,1,60), (3,101,8,2,40),
    (4,101,9,2,25), (5,102,10,1,35), (6,103,7,2,60),
    (7,104,10,1,35);
INSERT INTO AideAssignment VALUES
    (1,100,1,'09:05','09:20'), (2,101,1,'10:00','10:20'),
    (3,101,2,'10:20','10:35'), (4,103,2,'11:05','11:30');
-- Support lookups by patient, visit and aide.
CREATE INDEX visit_patient_date_idx ON Visit (PatientID, VisitDate);
CREATE INDEX visit_treatment_visit_idx ON VisitTreatment (VisitID);
CREATE INDEX aide_assignment_aide_idx ON AideAssignment (AideID, VisitID);
COMMIT;
