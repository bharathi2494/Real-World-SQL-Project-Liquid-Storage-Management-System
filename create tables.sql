Create database ZATX;
USE ZATX;

CREATE TABLE IF NOT EXISTS company ( 
company_id 			INT AUTO_INCREMENT PRIMARY KEY, 
company_name 		VARCHAR(100) NOT NULL, 
address				VARCHAR(100), 
contact_no 			VARCHAR(20), 
email 				VARCHAR(70) );

CREATE TABLE IF NOT EXISTS tanks ( 
tank_id				VARCHAR(30)  PRIMARY KEY, 
company_id			INT NOT NULL, 
tank_name 			VARCHAR(100), 
max_capacity 		DECIMAL(10,2) DEFAULT 2000.00, 
current_qty 		DECIMAL(10,2) DEFAULT 0.00, 
unit 				VARCHAR(10) DEFAULT "tonnes", 
location 			VARCHAR(100), 
FOREIGN KEY (company_id) 	REFERENCES company(company_id) );

CREATE TABLE IF NOT EXISTS customers ( 
custid 				INT AUTO_INCREMENT PRIMARY KEY, 
company_id 			INT NOT NULL, 
customer_name 		VARCHAR(100) NOT NULL, 
contact_person 			VARCHAR(100), 
contact_no 			VARCHAR(20), 
email 				VARCHAR(100), 
address 			VARCHAR(100), 
FOREIGN KEY (company_id) 	REFERENCES company(company_id) );

CREATE TABLE IF NOT EXISTS tank_fill_det (
    tranid 			INT AUTO_INCREMENT PRIMARY KEY,
    custid 			INT NOT NULL,
    trancode 			VARCHAR(20) NOT NULL,
    trandate 			DATE NOT NULL,
    vesselno 			VARCHAR(50),
    tank_id		 	VARCHAR(30)   NOT NULL,           # tank_id (FK to tanks.tank_id)
    qty 				DECIMAL(12,2) NOT NULL,
    created_at 			TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (custid) 		REFERENCES customers(custid), 
    FOREIGN KEY (tank_id) 	REFERENCES tanks(tank_id)
);

-- Insert sample rows to Company
INSERT INTO COMPANY VALUES(5001,'GATX','Jurong Singapore','+65-99999999','info@gatx.com');

-- Insert sample rows to Tank
INSERT INTO tanks values
(9001,5001,'Tank-A1',2000,500,'tonnes','Port Zone A'),
(9002,5001,'Tank-A2',2500,750,'tonnes',	'Port Zone A'),
(9003,5001, 'Tank-B1',3000,1000,'tonnes','Port Zone B'),
(9004,5001,	'Tank-B2',2000,0,'tonnes','Port Zone B'),
(9005,5001,	'Tank-C1',1500,200,'tonnes','Port Zone C');

-- Insert sample rows to Customers
Insert into customers values 
(3001,5001,'Exxon Chemicals','Royston Moh','65-98765432','roy.moh@exxon.com','Jurong, Singapore'),
(3002,5001,'DuPont Chemicals','Joanne Sng','65-87654321','jsng@dupont.com','Jurong, Singapore'),
(3003,5001,'BASF','V P Soh','65-76543210','vpsoh@basf.com','Jurong Singapore'),
(3004,5001,'Dow Chemical','Susan Lee','65-65432109','slee@dow.com','Jurong Singapore'),
(3005,5001,'Total Energy','Victor Tan','65-54321098','vic.tan@totenergy.com','Jurong,Singapore');

--  Checking if rows have been created successfully 

select * from company;
select * from customers;
select * from tanks;
select * from tank_fill_det;


