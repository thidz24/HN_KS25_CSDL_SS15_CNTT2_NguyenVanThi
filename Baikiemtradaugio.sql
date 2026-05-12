CREATE DATABASE StudentManagemen;
USE StudentManagemen;

-- Bảng Students
CREATE TABLE students(
	student_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(50) NOT NULL,
    total_debt DECIMAL(10,2) DEFAULT 0
);

-- Bảng Subjects
CREATE TABLE subjects(
	subject_id VARCHAR(5) PRIMARY KEY,
    subject_name VARCHAR(50) NOT NULL,
    credits INT CHECK(credits > 0)
);

-- Bảng Grades
CREATE TABLE grades(
	student_id VARCHAR(5),
    subject_id VARCHAR(5),
    score DECIMAL(4,2) CHECK (score BETWEEN 0 AND 10),
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id)
);

-- Bảng Grade_log
CREATE TABLE grade_log(
	log_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id VARCHAR(5),
    old_score DECIMAL(4,2),
    new_score DECIMAL(4,2),
    change_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES students(student_id)
);

INSERT INTO students (student_id, full_name, total_debt)
VALUES
('SV01', 'Nguyen Van An', 2500000),
('SV02', 'Tran Thi Bich', 1200000),
('SV03', 'Le Hoang Nam', 0),
('SV04', 'Pham Gia Huy', 500000),
('SV05', 'Vo Minh Thu', 3000000);

-- =========================
-- Dữ liệu bảng subjects
-- =========================
INSERT INTO subjects (subject_id, subject_name, credits)
VALUES
('SB01', 'Database Systems', 3),
('SB02', 'Web Development', 4),
('SB03', 'Data Structures', 3),
('SB04', 'Operating Systems', 4),
('SB05', 'Computer Networks', 3);

-- =========================
-- Dữ liệu bảng grades
-- =========================
INSERT INTO grades (student_id, subject_id, score)
VALUES
('SV01', 'SB01', 8.5),
('SV01', 'SB02', 7.0),
('SV01', 'SB03', 9.0),

('SV02', 'SB01', 6.5),
('SV02', 'SB04', 7.5),

('SV03', 'SB02', 8.0),
('SV03', 'SB03', 8.8),
('SV03', 'SB05', 9.2),

('SV04', 'SB01', 5.5),
('SV04', 'SB04', 6.0),

('SV05', 'SB02', 7.8),
('SV05', 'SB05', 8.4);

-- =========================
-- Dữ liệu bảng grade_log
-- =========================
INSERT INTO grade_log (student_id, old_score, new_score)
VALUES
('SV01', 7.5, 8.5),
('SV02', 5.0, 6.5),
('SV03', 8.0, 8.8),
('SV04', 4.5, 5.5),
('SV05', 7.0, 7.8);

DELIMITER //
CREATE TRIGGER tg_check_score
BEFORE INSERT ON grades

FOR EACH ROW

BEGIN

	IF NEW.score < 0 THEN
    SET NEW.score = 0;
	ELSEIF  NEW.score > 10 THEN
    SET NEW.score = 10;
    END IF;

END //
DELIMITER ;

START TRANSACTION;

INSERT INTO students(student_id, full_name)
VALUES ('SV02','Ha Bich Ngoc');

UPDATE students
SET total_debt = 5000000
WHERE student_id = 'SV02';

COMMIT ;

DELIMITER //
CREATE TRIGGER tg_log_grade_update
AFTER UPDATE ON grades

FOR EACH ROW

BEGIN

	IF OLD.score != NEW.score THEN
    INSERT INTO grade_log(student_id, old_score, new_score, change_date)
    VALUES (OLD.student_id, OLD.old_score, NEW.new_score, NOW());
    END IF;
    
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE sp_pay_tuition()
BEGIN

    DECLARE v_total_debt DECIMAL(10,2);

    START TRANSACTION;

    UPDATE students
    SET total_debt = total_debt - 2000000
    WHERE student_id = 'SV01';

    SELECT total_debt INTO v_total_debt
    FROM students
    WHERE student_id = 'SV01';
    
    IF v_total_debt < 0 THEN
	ROLLBACK;
	SELECT 'Lỗi: Số tiền đóng vượt quá nợ hiện tại. Giao dịch bị hủy.' AS thong_bao;
    ELSE
	COMMIT;
	SELECT 'Thành công: Đã đóng học phí 2,000,000 VNĐ.' AS thong_bao;
    END IF;
    
END //
DELIMITER ;

DELIMITER //
CREATE TRIGGER tg_prevent_pass_update
BEFORE UPDATE ON grades

FOR EACH ROW
BEGIN
	
    IF OLD.score > 4 THEN 
    SIGNAL SQLSTATE '3600'
    SET MESSAGE_TEXT = 'Không thể sửa điểm sinh viên đã qua môn!';
    END IF;
    
END //
DELIMITER ;


