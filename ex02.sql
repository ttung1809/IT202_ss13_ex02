-- Thử cập nhật hợp lệ: Pending → Completed
-- Trigger lỗi sẽ chặn luôn thao tác này dù hoàn toàn hợp lệ
UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 104;

-- Bước 1: Xóa trigger lỗi cũ
DELIMITER //
DROP TRIGGER IF EXISTS PreventStatusRevert //
DELIMITER ;

-- Bước 2: Tạo lại trigger đúng logic — kiểm tra OLD thay vì NEW
DELIMITER //

CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    -- Kiểm tra trạng thái CŨ (hiện tại trong DB) có phải 'Completed' không
    IF OLD.status = 'Completed' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Lỗi: Không được phép thao tác trên lịch khám đã hoàn thành!';
    END IF;
END //

DELIMITER ;