USE WizytyLekarskie;

BULK INSERT staging.Doctors
FROM 'D:\stud\sem6\msql\Doctors.txt'
WITH (FIRSTROW=2, FIELDTERMINATOR='\t', ROWTERMINATOR='\n', CODEPAGE='1250');

BULK INSERT staging.Patients
FROM 'D:\stud\sem6\msql\Patients.txt'
WITH (FIRSTROW=2, FIELDTERMINATOR='\t', ROWTERMINATOR='\n', CODEPAGE='1250');

BULK INSERT staging.Visits
FROM 'D:\stud\sem6\msql\Visits.txt'
WITH (FIRSTROW=2, FIELDTERMINATOR='\t', ROWTERMINATOR='\n', CODEPAGE='1250');