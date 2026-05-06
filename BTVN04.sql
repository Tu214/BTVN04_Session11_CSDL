CREATE DATABASE RikkeiClinicDB;
USE RikkeiClinicDB;


/* 1. Thiết kế luồng xử lý
	- Kiểm tra đầu vào: Nếu cả ID và Phone đều NULL, gán nợ = 0 và báo lỗi ngay (Chặn Kịch bản 1).

	- Truy vấn theo ID: Nếu ID có giá trị, tìm trong bảng Patients và Patient_Invoices.

	- Truy vấn theo Phone: Nếu ID trống nhưng Phone có giá trị, thực hiện tìm kiếm tương tự qua Phone.

	- Xử lý kết quả: Nếu không tìm thấy dữ liệu, gán nợ = 0 và báo "Không tìm thấy" (Chặn Kịch bản 2). Nếu tìm thấy, trả về số nợ và báo "Thành công".
*/
-- 2. Triển khai Code 

DELIMITER //
CREATE PROCEDURE GetPatientDebt(
    IN p_id INT, 
    IN p_phone VARCHAR(15), 
    OUT p_debt DECIMAL(18,2),
    OUT p_msg VARCHAR(100)    
)
BEGIN
    -- 1. Đặt giá trị mặc định ban đầu là NULL
    SET p_debt = NULL;

    -- 2. Kiểm tra: Nếu cả 2 đều trống thì báo lỗi và dừng luôn
    IF p_id IS NULL AND (p_phone IS NULL OR p_phone = '') THEN
        SET p_msg = 'Lỗi: Bạn chưa nhập thông tin gì cả!';
        SET p_debt = 0;
        
    ELSE
        -- 3. Tìm kiếm nợ và gán vào biến p_debt
        -- Dùng LEFT JOIN để lấy nợ từ bảng Patient_Invoices
        SELECT i.total_due INTO p_debt
        FROM Patients p
        LEFT JOIN Patient_Invoices i ON p.patient_id = i.patient_id
        WHERE (p.patient_id = p_id)          -- Tìm theo ID
           OR (p_id IS NULL AND p.phone = p_phone) -- Hoặc tìm theo Phone (nếu ID trống)
        LIMIT 1;

        -- 4. Kiểm tra kết quả sau khi tìm
        IF p_debt IS NOT NULL THEN
            -- Nếu p_debt có giá trị (kể cả nợ bằng 0) -> Tìm thấy bệnh nhân
            SET p_msg = 'Tra cứu thành công.';
        ELSE
            -- Nếu p_debt vẫn là NULL -> Không tìm thấy bệnh nhân nào khớp
            SET p_debt = 0;
            SET p_msg = 'Không tìm thấy thông tin bệnh nhân này!';
        END IF;
    END IF;
END //

DELIMITER ;

-- (1) Chỉ truyền ID: Tìm nợ cho Nguyen Van An (ID 1)
CALL GetPatientDebt(1, NULL, @debt1, @msg1);
SELECT @debt1 AS 'Tổng nợ', @msg1 AS 'Thông báo';

-- (2) Chỉ truyền Phone: Tìm nợ cho Tran Thi Binh (SĐT 0912222333)
CALL GetPatientDebt(NULL, '0912222333', @debt2, @msg2);
SELECT @debt2 AS 'Tổng nợ', @msg2 AS 'Thông báo';

-- (3) Truyền NULL cả 2: Kịch bản chặn lỗi bảo mật và tài nguyên
CALL GetPatientDebt(NULL, NULL, @debt3, @msg3);
SELECT @debt3 AS 'Tổng nợ', @msg3 AS 'Thông báo';

-- (4) Truyền dữ liệu không tồn tại: ID 9999
CALL GetPatientDebt(9999, NULL, @debt4, @msg4);
SELECT @debt4 AS 'Tổng nợ', @msg4 AS 'Thông báo';
