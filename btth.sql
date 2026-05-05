create database btth ;
use btth ;

CREATE TABLE Patients (
    Patient_ID CHAR(5) PRIMARY KEY, 
    Full_Name VARCHAR(100) NOT NULL,
    Admission_Time DATETIME DEFAULT CURRENT_TIMESTAMP
);
 
CREATE TABLE Vitals_Logs (
    Log_ID INT AUTO_INCREMENT PRIMARY KEY,
    Patient_ID CHAR(5), -- PHẢI LÀ CHAR(5) GIỐNG BẢNG PATIENTS
    Heart_Rate INT CHECK (Heart_Rate > 0),
    Blood_Pressure VARCHAR(20),
    Record_Time DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_patient_vitals 
        FOREIGN KEY (Patient_ID) REFERENCES Patients(Patient_ID)
);

create index idx_Vitals_Logs on Vitals_Logs(Patient_ID ,Record_Time) ;

create view ER_Dashboard_View as
select
    p.Patient_ID,
    p.Full_Name,
    coalesce(CAST(v.Heart_Rate as char), 'Pending') as Heart_Rate_Status,
    v.Blood_Pressure,
    v.Record_Time as Last_Update,
    case 
        when v.Heart_Rate is null then 'WAITING'
        when v.Heart_Rate > 120 or v.Heart_Rate < 50 then 'CRITICAL'
        else 'STABLE'
    end as Urgency_Level
from Patients p
left join Vitals_Logs v on p.Patient_ID = v.Patient_ID 
and v.Record_Time = (
    select MAX(Record_Time) 
    from Vitals_Logs 
    where Patient_ID = p.Patient_ID
);


INSERT INTO Patients (Patient_ID, Full_Name) VALUES ('BN001', N'Nguyễn Văn An'), ('BN002', N'Lê Thị Bình');
INSERT INTO Vitals_Logs (Patient_ID, Heart_Rate, Blood_Pressure) VALUES ('BN001', 75, '120/80');
INSERT INTO Vitals_Logs (Patient_ID, Heart_Rate, Blood_Pressure) VALUES ('BN001', 130, '140/90'); 


SELECT * FROM ER_Dashboard_View;

-- làm thử lỗi sai
update ER_Dashboard_View 
set Urgency_Level = 'STABLE' 
where Patient_ID = 'BN001';