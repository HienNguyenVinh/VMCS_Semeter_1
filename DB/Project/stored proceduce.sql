use bank_db;

-- Stored Procedure: process money transfer transactions.
DELIMITER //

CREATE PROCEDURE PerformTransfer(
    IN p_FromAccount VARCHAR(50),
    IN p_ToAccount VARCHAR(50),
    IN p_Amount DECIMAL(18,2),
    IN p_StaffID INT
)
BEGIN
    DECLARE v_FromBalance DECIMAL(18,2);
    
    -- handle error 
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL; -- return error to backend
    END;

    START TRANSACTION;

    SELECT Balance INTO v_FromBalance
    FROM Account
    WHERE AccountNumber = p_FromAccount
    FOR UPDATE;

    SELECT Balance INTO @temp_balance
    FROM Account
    WHERE AccountNumber = p_ToAccount
    FOR UPDATE;

    UPDATE Account SET Balance = Balance - p_Amount WHERE AccountNumber = p_FromAccount;
    UPDATE Account SET Balance = Balance + p_Amount WHERE AccountNumber = p_ToAccount;

    INSERT INTO Transaction (Type, Amount, Time, FromAccount, ToAccount, StaffID)
    VALUES ('Transfer', p_Amount, NOW(), p_FromAccount, p_ToAccount, p_StaffID);

    COMMIT;
END; //

DELIMITER ;


-- Stored proceduce: Calculate monthly interest
DELIMITER //

CREATE PROCEDURE CalculateMonthlyInterest()
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE v_AccountID INT;
    DECLARE v_AccountNumber VARCHAR(50);
    DECLARE v_Balance DECIMAL(18,2);
    DECLARE v_SavingRate DECIMAL(6,4);
    DECLARE v_NewBalance DECIMAL(18,2);
    DECLARE v_InterestAmount DECIMAL(18,2);

    DECLARE cur CURSOR FOR 
        SELECT a.ID, a.AccountNumber, a.Balance, s.SavingRate 
        FROM Account a 
        JOIN SavingAccount s ON a.ID = s.AccountID;
        
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    START TRANSACTION;

    OPEN cur;
    read_loop: LOOP
        FETCH cur INTO v_AccountID, v_AccountNumber, v_Balance, v_SavingRate;
        IF done THEN
            LEAVE read_loop;
        END IF;

        SET v_NewBalance = v_Balance * (1 + v_SavingRate / 12);
        SET v_InterestAmount = v_NewBalance - v_Balance;

        UPDATE Account 
        SET Balance = v_NewBalance 
        WHERE ID = v_AccountID;

        INSERT INTO Transaction (Type, Amount, Time, ToAccount)
        VALUES ('Interest_Monthly', v_InterestAmount, NOW(), v_AccountNumber);

    END LOOP;
    CLOSE cur;

    COMMIT;
END; //

DELIMITER ;


-- Stored Procedure: Calculate employee salaries
DELIMITER //

DROP PROCEDURE IF EXISTS GenerateStaffSalary //

CREATE PROCEDURE GenerateStaffSalary(IN p_Month INT, IN p_Year INT)
BEGIN
    SELECT 
        s.ID AS StaffID, 
        s.Name AS StaffName, 
        p.Name AS Position, 
        p.BaseSalary,
        IFNULL(p.Allowance, 0) AS Allowance,
        COUNT(sp.ID) AS DaysPresent,
        ROUND(((p.BaseSalary + IFNULL(p.Allowance, 0)) / 26) * COUNT(sp.ID), 2) AS TotalSalary
    FROM Staff s
    JOIN `Position` p ON s.PositionID = p.ID
    LEFT JOIN StaffPerformance sp ON s.ID = sp.StaffID 
          AND MONTH(sp.Date) = p_Month 
          AND YEAR(sp.Date) = p_Year 
          AND sp.Attendance = 'Present'
    GROUP BY s.ID, s.Name, p.Name, p.BaseSalary, p.Allowance;
END; //

DELIMITER ;