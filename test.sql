CREATE DATABASE student_management;
USE student_management;

CREATE TABLE Students (
	student_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(50) NOT NULL,
    total_debt DECIMAL(10,2) DEFAULT 0
);

CREATE TABLE Subjects (
	subject_id VARCHAR(5) PRIMARY KEY,
    subject_name VARCHAR(50) NOT NULL,
    credits INT CHECK (credits > 0)
);

CREATE TABLE Grades (
	student_id VARCHAR(5),
    subject_id VARCHAR(5),
    score DECIMAL(4,2) CHECK (score BETWEEN 0 AND 10),
    PRIMARY KEY (student_id, subject_id),
    FOREIGN KEY (student_id) REFERENCES Students(student_id),
    FOREIGN KEY (subject_id) REFERENCES Subjects(subject_id)
);

CREATE TABLE Grade_Log (
	log_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id VARCHAR(5),
    FOREIGN KEY (student_id) REFERENCES Students(student_id),
    old_score DECIMAL(4,2),
    new_score DECIMAL(4,2),
    change_date DATETIME DEFAULT CURRENT_TIMESTAMP()
);

-- Them sinh vien
INSERT INTO Students (student_id, full_name)
VALUES	
	('S0001', 'Nguyen Van A'),
    ('S0002', 'Nguyen Van B'),
    ('S0003', 'Nguyen Van C'),
    ('S0004', 'Nguyen Van D');

-- Them mon hoc
INSERT INTO Subjects (subject_id, subject_name, credits)
VALUES
	('SB001', 'Lap trinh C', 4),
    ('SB002', 'HTML & CSS', 3),
    ('SB003', 'Javascript', 6),
    ('SB004', 'Co so du lieu', 5);

INSERT INTO Grades (student_id, subject_id, score)
VALUES
	('S0001', 'SB001', 11),
    ('S0001', 'SB002', -1);
    
-- Cau 1:
drop trigger if exists tg_check_score;
DELIMITER //
CREATE TRIGGER tg_check_score
BEFORE INSERT
ON Grades
FOR EACH ROW
BEGIN 
	IF NEW.score > 10
		THEN SET NEW.score = 10;
	ELSEIF NEW.score < 0
		THEN SET NEW.score = 0;
	END IF;
END
// DELIMITER ;

-- Cau 2
START TRANSACTION;
INSERT INTO Students (student_id, full_name)
VALUES 
	('S0005', 'Ha Bich Ngoc');
UPDATE Students
SET total_debt = 5000000
WHERE student_id = 'S0005';
COMMIT;

-- Cau 3;
DELIMITER //
CREATE TRIGGER tg_log_grade_update 
AFTER UPDATE 
ON grades
FOR EACH ROW
BEGIN
	INSERT INTO Grade_Log (student_id, old_score, new_score, change_date)
    VALUES
		(OLD.student_id, OLD.score, NEW.score, NOW());
END
// DELIMITER ;

UPDATE Grades
SET score = 7
WHERE student_id = 'S0001' AND subject_id = 'SB002';

-- Cau 4:
DELIMITER //
CREATE PROCEDURE sp_pay_tuition()
BEGIN
	DECLARE v_total_debt DECIMAL(10,2);
	START TRANSACTION;
    SELECT total_debt INTO v_total_debt
    FROM Students
    WHERE student_id = 'S00001';
    
    SET v_total_debt = v_total_debt - 2000000;
    
    IF v_total_debt < 0
		THEN ROLLBACK;
	ELSE 
		COMMIT;
	END IF;
END
// DELIMITER ;

CALL sp_pay_tuition();

-- Cau 5:
DELIMITER //
CREATE TRIGGER tg_prevent_pass_update
BEFORE UPDATE
ON Grades
FOR EACH ROW
BEGIN
	IF OLD.score >= 4
		THEN 
			SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Sinh vien da qua mon khong can cap nhat diem nua :))';
	END IF;
END
// DELIMITER ;

UPDATE Grades
SET score = 9
WHERE student_id = 'S0001' AND subject_id = 'SB001';



