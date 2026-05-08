USE RikkeiClinicDB;

/*
	- Hệ thống cần tạo 2 Trigger: một cho thao tác INSERT và một cho UPDATE để kiểm tra trùng lịch khám của bác sĩ. 
    - Trigger được đặt ở thời điểm BEFORE để có thể chặn dữ liệu sai trước khi lưu vào database. 
    - Khi kiểm tra, hệ thống sẽ tìm các lịch có cùng bác sĩ và cùng thời gian khám nhưng không tính các lịch đã bị hủy Cancelled. 
    - Khi UPDATE, cần loại trừ bản ghi đang cập nhật để tránh trường hợp bị hiểu nhầm là lịch đang tự trùng với chính nó.
*/

DELIMITER //
CREATE TRIGGER trg_prevent_double_booking_insert
BEFORE INSERT ON Appointments
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1
        FROM Appointments
        WHERE doctor_id = NEW.doctor_id
			AND appointment_date = NEW.appointment_date
			AND status <> 'Cancelled'
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Bac si da co lich hen vao khung gio nay';
    END IF;
END //
DELIMITER ;

DELIMITER //
CREATE TRIGGER trg_prevent_double_booking_update
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1
        FROM Appointments
        WHERE doctor_id = NEW.doctor_id
			AND appointment_date = NEW.appointment_date
			AND status <> 'Cancelled'
			AND appointment_id <> NEW.appointment_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Bac si da co lich hen vao khung gio nay';
    END IF;
END //
DELIMITER ;

INSERT INTO Appointments (appointment_id, patient_id, doctor_id, appointment_date, status)
VALUES (200, 1, 101, '2026-06-11 09:00:00', 'Pending');

INSERT INTO Appointments (appointment_id, patient_id, doctor_id, appointment_date, status)
VALUES (201, 2, 101, '2026-06-10 08:30:00', 'Pending');

INSERT INTO Appointments (appointment_id, patient_id, doctor_id, appointment_date, status)
VALUES (202, 1, 101, '2026-05-02 10:00:00', 'Pending');

UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 104;