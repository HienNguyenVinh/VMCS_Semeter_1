use bank_db;

DELIMITER //

CREATE TRIGGER Before_Account_Update
BEFORE UPDATE ON Account
FOR EACH ROW
BEGIN
    IF NEW.Balance < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Transaction Error: Insufficient account balance to complete the transaction!';
    END IF;
END; //

DELIMITER ;

-- Prevent updating and deleting transactions
DELIMITER //

CREATE TRIGGER Prevent_Transaction_Update
BEFORE UPDATE ON Transaction
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' 
    SET MESSAGE_TEXT = 'Security: Modifying recorded transaction history is not allowed!';
END; //

-- Prevent deleting transactions
CREATE TRIGGER Prevent_Transaction_Delete
BEFORE DELETE ON Transaction
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' 
    SET MESSAGE_TEXT = 'Security: Deleting transaction history is not allowed!';
END; //

DELIMITER ;
