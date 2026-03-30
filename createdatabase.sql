USE master;

ALTER DATABASE WizytyLekarskie SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
DROP DATABASE WizytyLekarskie;

IF DB_ID('WizytyLekarskie') IS NOT NULL
    DROP DATABASE WizytyLekarskie;

CREATE DATABASE WizytyLekarskie COLLATE Polish_CI_AS;

USE WizytyLekarskie;

EXEC('CREATE SCHEMA staging');

CREATE TABLE staging.Patients (
    PatientID   NVARCHAR(50),
    FirstName   NVARCHAR(100),
    LastName    NVARCHAR(100),
    PESEL       NVARCHAR(20)
);

CREATE TABLE staging.Doctors (
    DoctorID        NVARCHAR(50),
    FirstName       NVARCHAR(100),
    LastName        NVARCHAR(100),
    Specialization  NVARCHAR(100)
);

CREATE TABLE staging.Visits (
    VisitID     NVARCHAR(50),
    PatientID   NVARCHAR(50),
    DoctorID    NVARCHAR(50),
    VisitDate   NVARCHAR(20),
    Diagnosis   NVARCHAR(500)
);

CREATE TABLE staging.ErrorLog (
    ErrorID     INT IDENTITY(1,1) PRIMARY KEY,
    SourceTable NVARCHAR(50),
    RecordData  NVARCHAR(1000),
    ErrorReason NVARCHAR(500),
    LoggedAt    DATETIME DEFAULT GETDATE()
);

CREATE TABLE dbo.Doctors (
    DoctorID        INT PRIMARY KEY,
    FirstName       NVARCHAR(100) NOT NULL,
    LastName        NVARCHAR(100) NOT NULL,
    Specialization  NVARCHAR(100) NOT NULL
);

CREATE TABLE dbo.Patients (
    PatientID   INT PRIMARY KEY,
    FirstName   NVARCHAR(100) NOT NULL,
    LastName    NVARCHAR(100) NOT NULL,
    PESEL       CHAR(11)      NOT NULL,
    CONSTRAINT UQ_PESEL UNIQUE (PESEL)
);

CREATE TABLE dbo.Visits (
    VisitID     INT PRIMARY KEY,
    PatientID   INT NOT NULL,
    DoctorID    INT NOT NULL,
    VisitDate   DATE NOT NULL,
    Diagnosis   NVARCHAR(500) NOT NULL,
    CONSTRAINT FK_Visits_Patients FOREIGN KEY (PatientID) REFERENCES dbo.Patients(PatientID),
    CONSTRAINT FK_Visits_Doctors  FOREIGN KEY (DoctorID)  REFERENCES dbo.Doctors(DoctorID)
);