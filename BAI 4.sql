CREATE TABLE Pharmacy_Inventory (
    Inventory_ID INT AUTO_INCREMENT PRIMARY KEY,
    Drug_Name VARCHAR(255),
    Batch_Number VARCHAR(50),
    Expiry_Date DATE,
    Quantity INT
);

DELIMITER //

CREATE PROCEDURE SeedPharmacyData()
BEGIN
    DECLARE i INT DEFAULT 1;

    WHILE i <= 2000000 DO

        INSERT INTO Pharmacy_Inventory
        (
            Drug_Name,
            Batch_Number,
            Expiry_Date,
            Quantity
        )
        VALUES
        (
            CONCAT('Paracetamol ', i MOD 100),
            CONCAT('BATCH_', i),
            DATE_ADD('2025-01-01', INTERVAL (i MOD 1000) DAY),
            FLOOR(RAND() * 1000)
        );

        SET i = i + 1;

    END WHILE;
END //

DELIMITER ;

CALL SeedPharmacyData();

CREATE INDEX Index_Drug_Name ON Pharmacy_Inventory(Drug_Name);
CREATE INDEX Index_Expiry_Date ON Pharmacy_Inventory(Expiry_Date);
EXPLAIN ANALYZE
SELECT *
FROM Pharmacy_Inventory
WHERE Drug_Name = 'Paracetamol 50'
AND Expiry_Date < '2026-01-01';
-- Cũng nhanh nhưng chưa tối ưu nhất vì chưa có 1 index chính

DROP INDEX idx_drug_name
ON Pharmacy_Inventory;

DROP INDEX idx_expiry_date
ON Pharmacy_Inventory;

CREATE INDEX Index_ED_DN ON Pharmacy_Inventory(Drug_Name,Expiry_Date);
EXPLAIN ANALYZE
SELECT *
FROM Pharmacy_Inventory
WHERE Drug_Name = 'Paracetamol 50'
AND Expiry_Date < '2026-01-01';
 -- lọc theo Drug_Name
-- trong tập nhỏ đó tiếp tục lọc Expiry_Date
-- Chạy nhanh hơn

-- ->Composite Index mạnh hơn vì dữ liệu đã được sắp xếp thứ tự Drug_Name đến Expiry_Date, còn Hai index riêng thì hệ thống phải chọn 1 trong 2 gây lâu hơn