
CREATE TABLE Medicines (
    MedicineID INT AUTO_INCREMENT PRIMARY KEY,
    MedicineName VARCHAR(255) NOT NULL,
    Stock INT NOT NULL,
    Price DECIMAL(15,2) NOT NULL
);


CREATE TABLE Price_Changes_Log (
    LogID INT AUTO_INCREMENT PRIMARY KEY,
    MedicineID INT NOT NULL,
    OldPrice DECIMAL(15,2) NOT NULL,
    NewPrice DECIMAL(15,2) NOT NULL,
    ChangeType VARCHAR(20) NOT NULL,   -- 'TĂNG GIÁ' hoặc 'GIẢM GIÁ'
    Difference DECIMAL(15,2) NOT NULL,
    ChangeDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (MedicineID) REFERENCES Medicines(MedicineID)
);
DELIMITER $$

CREATE TRIGGER trg_price_update
AFTER UPDATE ON Medicines
FOR EACH ROW
BEGIN
    -- Kiểm tra giá mới hợp lệ
    IF NEW.Price <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Lỗi: Giá thuốc mới không hợp lệ';
    END IF;

    -- Chỉ xử lý khi giá thay đổi
    IF OLD.Price <> NEW.Price THEN
        IF NEW.Price > OLD.Price THEN
            INSERT INTO Price_Changes_Log(MedicineID, OldPrice, NewPrice, ChangeType, Difference)
            VALUES (NEW.MedicineID, OLD.Price, NEW.Price, 'TĂNG GIÁ', NEW.Price - OLD.Price);
        ELSEIF NEW.Price < OLD.Price THEN
            INSERT INTO Price_Changes_Log(MedicineID, OldPrice, NewPrice, ChangeType, Difference)
            VALUES (NEW.MedicineID, OLD.Price, NEW.Price, 'GIẢM GIÁ', OLD.Price - NEW.Price);
        END IF;
    END IF;
END$$

DELIMITER ;


-- Thêm dữ liệu mẫu
INSERT INTO Medicines (MedicineName, Stock, Price) VALUES
('Paracetamol', 100, 5000),
('Amoxicillin', 50, 12000);

-- Trường hợp 1: Tăng giá hợp lệ
UPDATE Medicines SET Price = 6000 WHERE MedicineID = 1;

-- Trường hợp 2: Giảm giá hợp lệ
UPDATE Medicines SET Price = 10000 WHERE MedicineID = 2;

-- Trường hợp 3: Cập nhật tồn kho (giá không đổi - không sinh log)
UPDATE Medicines SET Stock = 200 WHERE MedicineID = 1;

-- Trường hợp 4: Giá mới âm (chặn + báo lỗi)
UPDATE Medicines SET Price = -5000 WHERE MedicineID = 1;
