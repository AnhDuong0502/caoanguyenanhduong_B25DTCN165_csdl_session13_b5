CREATE DATABASE RikkeiClinicDB;
USE RikkeiClinicDB;

CREATE TABLE Patients (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL
);

CREATE TABLE Employees (
    employee_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    position VARCHAR(50) NOT NULL
);

CREATE TABLE Appointments (
    appointment_id INT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    appointment_date DATETIME NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES Employees(employee_id)
);

INSERT INTO Patients
VALUES
(1, 'Nguyen Van An'),
(2, 'Tran Thi Binh'),
(3, 'Le Hoang Cuong');

INSERT INTO Employees
VALUES
(101, 'Dr. Hoang Minh', 'Doctor'),
(102, 'Dr. Lan Anh', 'Doctor');

INSERT INTO Appointments
VALUES
(1, 1, 101, '2026-06-10 08:00:00', 'Pending'),
(2, 2, 101, '2026-06-10 09:00:00', 'Cancelled');

DROP TRIGGER IF EXISTS trg_CheckDoctorSchedule_Insert;
DROP TRIGGER IF EXISTS trg_CheckDoctorSchedule_Update;

DELIMITER $$

CREATE TRIGGER trg_CheckDoctorSchedule_Insert
BEFORE INSERT
ON Appointments
FOR EACH ROW
BEGIN

    DECLARE v_count INT;

    SELECT COUNT(*)
    INTO v_count
    FROM Appointments
    WHERE doctor_id = NEW.doctor_id
    AND appointment_date = NEW.appointment_date
    AND status <> 'Cancelled';

    IF v_count > 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';

    END IF;

END$$

CREATE TRIGGER trg_CheckDoctorSchedule_Update
BEFORE UPDATE
ON Appointments
FOR EACH ROW
BEGIN

    DECLARE v_count INT;

    SELECT COUNT(*)
    INTO v_count
    FROM Appointments
    WHERE doctor_id = NEW.doctor_id
    AND appointment_date = NEW.appointment_date
    AND status <> 'Cancelled'
    AND appointment_id <> OLD.appointment_id;

    IF v_count > 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';

    END IF;

END$$

DELIMITER ;

INSERT INTO Appointments
VALUES
(3, 3, 101, '2026-06-10 10:00:00', 'Pending');

SELECT * FROM Appointments;

INSERT INTO Appointments
VALUES
(4, 2, 101, '2026-06-10 08:00:00', 'Pending');

INSERT INTO Appointments
VALUES
(5, 3, 101, '2026-06-10 09:00:00', 'Pending');

SELECT * FROM Appointments;

UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 1;

SELECT * FROM Appointments;