USE WizytyLekarskie;

-- RAPORT 1: Pacjenci z listą wizyt i lekarzami
SELECT
    p.PatientID   AS "@ID",
    p.FirstName   AS "@FirstName",
    p.LastName    AS "@LastName",
    p.PESEL       AS "@PESEL",
    (
        SELECT
            v.VisitID                               AS "@ID",
            d.FirstName + ' ' + d.LastName          AS "@Doctor",
            CONVERT(NVARCHAR(10), v.VisitDate, 120) AS "@Date",
            v.Diagnosis                             AS "@Diagnosis"
        FROM dbo.Visits v
        JOIN dbo.Doctors d ON v.DoctorID = d.DoctorID
        WHERE v.PatientID = p.PatientID
        FOR XML PATH('Visit'), ROOT('Visits'), TYPE
    )
FROM dbo.Patients p
ORDER BY p.PatientID
FOR XML PATH('Patient'), ROOT('Patients');

-- RAPORT 2: Grupowanie po lekarzu
SELECT
    d.DoctorID        AS "@ID",
    d.FirstName       AS "@FirstName",
    d.LastName        AS "@LastName",
    d.Specialization  AS "@Specialization",
    (
        SELECT
            v.VisitID                               AS "@ID",
            p.FirstName + ' ' + p.LastName          AS "@Patient",
            p.PESEL                                 AS "@PESEL",
            CONVERT(NVARCHAR(10), v.VisitDate, 120) AS "@Date",
            v.Diagnosis                             AS "@Diagnosis"
        FROM dbo.Visits v
        JOIN dbo.Patients p ON v.PatientID = p.PatientID
        WHERE v.DoctorID = d.DoctorID
        FOR XML PATH('Visit'), ROOT('Visits'), TYPE
    )
FROM dbo.Doctors d
ORDER BY d.DoctorID
FOR XML PATH('Doctor'), ROOT('Doctors');

-- RAPORT 3: Grupowanie po diagnozie
SELECT
    v.Diagnosis AS "@Name",
    (
        SELECT
            vis.VisitID                                 AS "@ID",
            p.FirstName + ' ' + p.LastName              AS "@Patient",
            d.FirstName + ' ' + d.LastName              AS "@Doctor",
            CONVERT(NVARCHAR(10), vis.VisitDate, 120)   AS "@Date"
        FROM dbo.Visits vis
        JOIN dbo.Patients p ON vis.PatientID = p.PatientID
        JOIN dbo.Doctors  d ON vis.DoctorID  = d.DoctorID
        WHERE vis.Diagnosis = v.Diagnosis
        FOR XML PATH('Visit'), ROOT('Visits'), TYPE
    )
FROM (SELECT DISTINCT Diagnosis FROM dbo.Visits) v
ORDER BY v.Diagnosis
FOR XML PATH('Diagnosis'), ROOT('Diagnoses');