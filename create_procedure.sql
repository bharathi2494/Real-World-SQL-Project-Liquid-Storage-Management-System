use zatx;

SET SQL_SAFE_UPDATES = 0;

DROP PROCEDURE IF EXISTS sp_tankfill;
DELIMITER &&
CREATE PROCEDURE sp_tankfill(
	IN p_custid	INT,
	IN p_trancode	VARCHAR(20),
	IN p_trandate	DATE,
	IN p_vesselno		VARCHAR(20),
	IN p_tank_id		INT,
	IN p_tranqty	INT,
    OUT p_result_message	VARCHAR(255)
)
	proc_main:
	BEGIN
		DECLARE v_cust_count 	INT;
		DECLARE v_tank_count 	INT;
        DECLARE v_max_capacity 	DECIMAL(10,2);
        DECLARE v_current_qty 	DECIMAL(10,2);
        DECLARE v_newbal DECIMAL(10,2);
        DECLARE v_tranid 	INT; 
        DECLARE v_tranqty INT;
        DECLARE v_error_text_message VARCHAR(255);
    
    	DECLARE EXIT HANDLER FOR SQLEXCEPTION
		BEGIN
			ROLLBACK;
			RESIGNAL;
		END;
        
-- initialize output parameter
		SET p_result_message='success';
  
        START TRANSACTION;
        
-- chechpoint 1: customer validation
		SELECT count(*) 
        INTO v_cust_count 
        FROM customers
        WHERE custid=p_custid;
        
        IF v_cust_count= 0 THEN
			SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT= 'Customer does not exists';
            LEAVE proc_main;
		END IF;
	
-- checkpoint 2: Tank validation
		SELECT max_capacity, current_qty
        INTO v_max_capacity, v_current_qty
        FROM tanks
        WHERE tank_id=p_tank_id;
        
        IF ROW_COUNT() = 0 THEN
			SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT= 'Tank does not exists';
            LEAVE proc_main;
		END IF;
        
-- checkpoint 3: Minimum quantity validation (Ensure meaningful transaction quantity)
		IF p_tranqty <= 1 Then
			SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Transaction quantity should be greater than 1';
            LEAVE proc_main;
		END IF;
 
 -- checkpoint 3: capacity overflow validation (prevent tank overflow)
		set v_newbal = p_tranqty + v_current_qty;
        
		IF v_newbal > v_max_capacity THEN
			SET v_error_text_message=CONCAT ( 'Filling exceeds max capacity. current:', v_current_qty, 'max_capacity:', v_max_capacity);
            SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT= v_error_text_message;
			LEAVE proc_main;
		END IF;
            
		SET v_tranid=0;
            
-- Insert Transaction Record
		INSERT INTO tank_fill_det (custid, trancode, trandate, vesselno, tank_id, tranqty, created_at)
		VALUES (p_custid, p_trancode, p_trandate, p_vesselno, p_tank_id, p_tranqty, current_timestamp());
            
		set v_tranid= LAST_INSERT_ID();
            
		IF v_tranid > 0 THEN
			select "Transaction success" as message;
		ELSE
			select "Tank filling operation failed" as message;
		END IF;
            
		UPDATE tanks set current_qty = current_qty + p_tranqty
		where tank_id=p_tank_id;
            
		IF ROW_COUNT()=0 THEN
			SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT= 'No tank record found for updating the balance . STOP and Exit';
		END IF;
	COMMIT;
    END &&
    DELIMITER ;
    
-- Test Case 1: Successful Fill
call sp_tankfill(3002, 'TANKFILL', '2024-01-15', 'SHIP-A123', 9001, 500, @p_result_message);
select @p_result_message as message;

-- Test Case 2: Invalid Customer
call sp_tankfill(4002, 'TANKFILL', curdate(), 'SHIP-A124', 9002, 1000, @message);
select @message as message;

-- Test Case 3: Invalid Tank
call sp_tankfill(3002, 'TANKFILL', curdate(), 'SHIP-A124', 3002, 1000, @message);
select @message as message;	

-- Test Case 4: Invalid Quantity
call sp_tankfill(3002, 'TANKFILL', curdate(), 'SHIP-A124', 9002, 1, @message);
select @message as message;	

-- Test Case 5: Capacity Overflow
call sp_tankfill(3001, 'TANKFILL', '2024-01-15', 'SHIP-A123', 9001, 600, @p_result_message);
select @p_result_message as message;

            
		
	
    
    
	

