USE WizytyLekarskie;

DELETE FROM dbo.Visits;
DELETE FROM dbo.Patients;
DELETE FROM dbo.Doctors;
DELETE FROM staging.ErrorLog;

-- ============================================================
-- WALIDACJA I PRZENIESIENIE: Doctors
-- ============================================================

INSERT INTO staging.ErrorLog (SourceTable, RecordData, ErrorReason)
SELECT
    'staging.Doctors',
    CONCAT('DoctorID=', DoctorID, ', ', FirstName, ' ', LastName),
    'NULL lub pusty identyfikator / imię / nazwisko / specjalizacja'
FROM staging.Doctors
WHERE
    DoctorID IS NULL OR LTRIM(RTRIM(DoctorID)) = ''
    OR FirstName IS NULL OR LTRIM(RTRIM(FirstName)) = ''
    OR LastName IS NULL OR LTRIM(RTRIM(LastName)) = ''
    OR Specialization IS NULL OR LTRIM(RTRIM(Specialization)) = '';

INSERT INTO dbo.Doctors (DoctorID, FirstName, LastName, Specialization)
SELECT
    CAST(DoctorID AS INT),
    LTRIM(RTRIM(FirstName)),
    LTRIM(RTRIM(LastName)),
    LTRIM(RTRIM(Specialization))
FROM staging.Doctors
WHERE
    DoctorID IS NOT NULL AND LTRIM(RTRIM(DoctorID)) <> ''
    AND FirstName IS NOT NULL AND LTRIM(RTRIM(FirstName)) <> ''
    AND LastName IS NOT NULL AND LTRIM(RTRIM(LastName)) <> ''
    AND Specialization IS NOT NULL AND LTRIM(RTRIM(Specialization)) <> ''
    AND ISNUMERIC(DoctorID) = 1;

PRINT CONCAT('Doctors załadowane: ', @@ROWCOUNT, ' rekordów.');

-- ============================================================
-- WALIDACJA I PRZENIESIENIE: Patients
-- ============================================================

INSERT INTO staging.ErrorLog (SourceTable, RecordData, ErrorReason)
SELECT
    'staging.Patients',
    CONCAT('PatientID=', PatientID, ', PESEL=', PESEL),
    CASE
        WHEN PatientID IS NULL OR LTRIM(RTRIM(PatientID)) = '' THEN 'Brak PatientID'
        WHEN FirstName IS NULL OR LTRIM(RTRIM(FirstName)) = '' THEN 'Brak FirstName'
        WHEN LastName  IS NULL OR LTRIM(RTRIM(LastName))  = '' THEN 'Brak LastName'
        WHEN PESEL IS NULL OR LEN(LTRIM(RTRIM(PESEL))) <> 11  THEN 'Nieprawidłowy PESEL (wymagane 11 cyfr)'
        WHEN PESEL NOT LIKE '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]' THEN 'PESEL zawiera znaki niebędące cyframi'
        ELSE 'Inny błąd'
    END
FROM staging.Patients
WHERE
    PatientID IS NULL OR LTRIM(RTRIM(PatientID)) = ''
    OR FirstName IS NULL OR LTRIM(RTRIM(FirstName)) = ''
    OR LastName  IS NULL OR LTRIM(RTRIM(LastName))  = ''
    OR PESEL IS NULL
    OR LEN(LTRIM(RTRIM(PESEL))) <> 11
    OR PESEL NOT LIKE '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]';

INSERT INTO dbo.Patients (PatientID, FirstName, LastName, PESEL)
SELECT
    CAST(PatientID AS INT),
    LTRIM(RTRIM(FirstName)),
    LTRIM(RTRIM(LastName)),
    LTRIM(RTRIM(PESEL))
FROM staging.Patients
WHERE
    PatientID IS NOT NULL AND LTRIM(RTRIM(PatientID)) <> ''
    AND FirstName IS NOT NULL AND LTRIM(RTRIM(FirstName)) <> ''
    AND LastName  IS NOT NULL AND LTRIM(RTRIM(LastName))  <> ''
    AND PESEL IS NOT NULL
    AND LEN(LTRIM(RTRIM(PESEL))) = 11
    AND PESEL LIKE '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'
    AND ISNUMERIC(PatientID) = 1;

PRINT CONCAT('Patients załadowane: ', @@ROWCOUNT, ' rekordów.');

-- ============================================================
-- WALIDACJA I PRZENIESIENIE: Visits
-- ============================================================

INSERT INTO staging.ErrorLog (SourceTable, RecordData, ErrorReason)
SELECT
    'staging.Visits',
    CONCAT('VisitID=', VisitID, ', PatientID=', PatientID, ', DoctorID=', DoctorID, ', Date=', VisitDate),
    CASE
        WHEN VisitID   IS NULL OR LTRIM(RTRIM(VisitID))   = '' THEN 'Brak VisitID'
        WHEN PatientID IS NULL OR LTRIM(RTRIM(PatientID)) = '' THEN 'Brak PatientID'
        WHEN DoctorID  IS NULL OR LTRIM(RTRIM(DoctorID))  = '' THEN 'Brak DoctorID'
        WHEN VisitDate IS NULL OR LTRIM(RTRIM(VisitDate)) = '' THEN 'Brak daty wizyty'
        WHEN ISDATE(VisitDate) = 0                             THEN 'Nieprawidłowy format daty'
        WHEN NOT EXISTS (SELECT 1 FROM dbo.Patients WHERE PatientID = TRY_CAST(v.PatientID AS INT)) THEN 'PatientID nie istnieje w tabeli Patients'
        WHEN NOT EXISTS (SELECT 1 FROM dbo.Doctors  WHERE DoctorID  = TRY_CAST(v.DoctorID  AS INT)) THEN 'DoctorID nie istnieje w tabeli Doctors'
        ELSE 'Inny błąd'
    END
FROM staging.Visits v
WHERE
    VisitID   IS NULL OR LTRIM(RTRIM(VisitID))   = ''
    OR PatientID IS NULL OR LTRIM(RTRIM(PatientID)) = ''
    OR DoctorID  IS NULL OR LTRIM(RTRIM(DoctorID))  = ''
    OR VisitDate IS NULL OR LTRIM(RTRIM(VisitDate)) = ''
    OR ISDATE(VisitDate) = 0
    OR NOT EXISTS (SELECT 1 FROM dbo.Patients WHERE PatientID = TRY_CAST(v.PatientID AS INT))
    OR NOT EXISTS (SELECT 1 FROM dbo.Doctors  WHERE DoctorID  = TRY_CAST(v.DoctorID  AS INT));

INSERT INTO dbo.Visits (VisitID, PatientID, DoctorID, VisitDate, Diagnosis)
SELECT
    CAST(VisitID   AS INT),
    CAST(PatientID AS INT),
    CAST(DoctorID  AS INT),
    CAST(VisitDate AS DATE),
    LTRIM(RTRIM(Diagnosis))
FROM staging.Visits v
WHERE
    VisitID   IS NOT NULL AND LTRIM(RTRIM(VisitID))   <> ''
    AND PatientID IS NOT NULL AND LTRIM(RTRIM(PatientID)) <> ''
    AND DoctorID  IS NOT NULL AND LTRIM(RTRIM(DoctorID))  <> ''
    AND VisitDate IS NOT NULL AND ISDATE(VisitDate) = 1
    AND EXISTS (SELECT 1 FROM dbo.Patients WHERE PatientID = TRY_CAST(v.PatientID AS INT))
    AND EXISTS (SELECT 1 FROM dbo.Doctors  WHERE DoctorID  = TRY_CAST(v.DoctorID  AS INT))
    AND ISNUMERIC(VisitID) = 1;

PRINT CONCAT('Visits załadowane: ', @@ROWCOUNT, ' rekordów.');

SELECT SourceTable, ErrorReason, COUNT(*) AS Liczba
FROM staging.ErrorLog
GROUP BY SourceTable, ErrorReason
ORDER BY SourceTable;