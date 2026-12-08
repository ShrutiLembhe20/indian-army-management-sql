DROP DATABASE IF EXISTS indian_army_db_S;
CREATE DATABASE indian_army_db_S;
USE indian_army_db_S;

CREATE TABLE commands(
 command_id INT AUTO_INCREMENT PRIMARY KEY,
 command_name VARCHAR(80) NOT NULL UNIQUE,
 headquarters_city VARCHAR(50),
 established_year INT
);

CREATE TABLE units(
 unit_id INT AUTO_INCREMENT PRIMARY KEY,
 unit_code VARCHAR(20) NOT NULL UNIQUE,
 unit_name VARCHAR(100) NOT NULL,
 unit_type VARCHAR(50),
 command_id INT NOT NULL,
 FOREIGN KEY(command_id) REFERENCES commands(command_id)
);

CREATE TABLE ranks(
 rank_id INT AUTO_INCREMENT PRIMARY KEY,
 rank_name VARCHAR(50) NOT NULL UNIQUE,
 rank_category VARCHAR(40),
 pay_level INT,
 monthly_salary DECIMAL(12,2) DEFAULT 0,
 CHECK(monthly_salary>=0)
);

CREATE TABLE personnel(
 personnel_id INT AUTO_INCREMENT PRIMARY KEY,
 service_no VARCHAR(20) NOT NULL UNIQUE,
 full_name VARCHAR(100) NOT NULL,
 gender VARCHAR(10),
 date_of_birth DATE NOT NULL,
 date_of_enlistment DATE NOT NULL,
 rank_id INT NOT NULL,
 unit_id INT NOT NULL,
 trade VARCHAR(60),
 phone VARCHAR(25),
 service_status VARCHAR(20) DEFAULT 'Active',
 FOREIGN KEY(rank_id) REFERENCES ranks(rank_id),
 FOREIGN KEY(unit_id) REFERENCES units(unit_id),
 CHECK(service_status IN('Active','Retired','Leave','Training')),
 CHECK(date_of_enlistment>date_of_birth)
);

CREATE TABLE training_courses(
 course_id INT AUTO_INCREMENT PRIMARY KEY,
 course_name VARCHAR(100) NOT NULL,
 course_type VARCHAR(50),
 duration_days INT NOT NULL,
 training_center VARCHAR(100),
 CHECK(duration_days>0)
);

CREATE TABLE personnel_training(
 training_id INT AUTO_INCREMENT PRIMARY KEY,
 personnel_id INT NOT NULL,
 course_id INT NOT NULL,
 start_date DATE NOT NULL,
 end_date DATE,
 result VARCHAR(20),
 score DECIMAL(5,2),
 FOREIGN KEY(personnel_id) REFERENCES personnel(personnel_id),
 FOREIGN KEY(course_id) REFERENCES training_courses(course_id),
 CHECK(score IS NULL OR score BETWEEN 0 AND 100)
);

CREATE TABLE equipment(
 equipment_id INT AUTO_INCREMENT PRIMARY KEY,
 equipment_code VARCHAR(30) NOT NULL UNIQUE,
 equipment_name VARCHAR(100) NOT NULL,
 equipment_category VARCHAR(50),
 quantity INT DEFAULT 1,
 condition_status VARCHAR(30) DEFAULT 'Serviceable',
 unit_id INT NOT NULL,
 FOREIGN KEY(unit_id) REFERENCES units(unit_id),
 CHECK(quantity>=0)
);

CREATE TABLE inventory_items(
 item_id INT AUTO_INCREMENT PRIMARY KEY,
 item_code VARCHAR(30) NOT NULL UNIQUE,
 item_name VARCHAR(100) NOT NULL,
 category VARCHAR(50),
 current_stock INT DEFAULT 0,
 reorder_level INT DEFAULT 10,
 unit_cost DECIMAL(10,2) DEFAULT 0,
 unit_id INT NOT NULL,
 FOREIGN KEY(unit_id) REFERENCES units(unit_id),
 CHECK(current_stock>=0)
);

SHOW TABLES;
DESCRIBE personnel;
-- ------------------------------------------------------------
-- BASIC SELECT(used to retrive data from the table)
-- ------------------------------------------------------------
SELECT * FROM personnel;
SELECT service_no,full_name,trade,service_status FROM personnel;
-- ------------------------------------------------------------
-- WHERE(used to filter records according to conditions)
-- ------------------------------------------------------------
SELECT * FROM personnel WHERE gender='Female';
SELECT * FROM personnel WHERE service_status='Active' AND gender='Female';
SELECT * FROM personnel WHERE trade='Infantry' OR trade='Engineering';
SELECT * FROM personnel WHERE date_of_enlistment BETWEEN '2015-01-01' AND '2022-12-31';
SELECT * FROM personnel WHERE unit_id IN(1,2,3);
SELECT * FROM personnel WHERE full_name LIKE 'A%';

-- ------------------------------------------------------------
-- ORDER BY(used to arrange results ASC and DESC order)
-- ------------------------------------------------------------
SELECT service_no,full_name,date_of_enlistment FROM personnel ORDER BY date_of_enlistment ASC;
SELECT service_no,full_name,date_of_enlistment FROM personnel ORDER BY date_of_enlistment DESC;

-- ------------------------------------------------------------
-- GROUP BY(groups rows having the same value for analysis)
-- ------------------------------------------------------------
SELECT service_status,COUNT(*) AS total_personnel FROM personnel GROUP BY service_status;
SELECT trade,COUNT(*) AS personnel_count FROM personnel GROUP BY trade;
SELECT unit_id,COUNT(*) AS personnel_count FROM personnel GROUP BY unit_id;
SELECT equipment_category,SUM(quantity) AS total_quantity FROM equipment GROUP BY equipment_category;
SELECT category,SUM(current_stock) AS total_stock FROM inventory_items GROUP BY category;


-- HAVING with GROUP BY(filters group results after group by)
SELECT unit_id,COUNT(*) AS personnel_count
FROM personnel GROUP BY unit_id HAVING COUNT(*)>=2;

-- ------------------------------------------------------------
-- UPDATE
-- ------------------------------------------------------------
-- single row
UPDATE personnel SET phone='9111111111' WHERE service_no='IA001';

-- multiple columns
UPDATE personnel SET trade='Infantry',service_status='Active' WHERE service_no='IA006';

-- multiple rows
UPDATE personnel SET service_status='Active' WHERE service_status='Training';

-- ------------------------------------------------------------
-- DELETE (safe: non-existing IDs/conditions, will not remove real rows)
-- ------------------------------------------------------------
DELETE FROM personnel WHERE personnel_id=99999;
DELETE FROM personnel WHERE service_status='Test';

-- ------------------------------------------------------------
-- TRUNCATE demo (separate scratch table, does not touch project data)
-- ------------------------------------------------------------
CREATE TABLE truncate_demo(demo_id INT PRIMARY KEY AUTO_INCREMENT,demo_name VARCHAR(50));
INSERT INTO truncate_demo(demo_name) VALUES('Demo 1'),('Demo 2'),('Demo 3');
TRUNCATE TABLE truncate_demo;
DROP TABLE truncate_demo;

-- ------------------------------------------------------------
-- ALTER TABLE
-- ------------------------------------------------------------
-- ADD
ALTER TABLE personnel ADD emergency_contact VARCHAR(20);
-- DROP
ALTER TABLE personnel DROP COLUMN emergency_contact;
-- MODIFY
ALTER TABLE personnel MODIFY phone VARCHAR(30);
-- CHANGE (renames phone -> contact_number for the rest of the script)
ALTER TABLE personnel CHANGE phone contact_number VARCHAR(30);

-- ------------------------------------------------------------
-- CONSTRAINTS (added/removed explicitly via ALTER TABLE)
-- ------------------------------------------------------------
CREATE TABLE constraint_demo(demo_id INT, demo_code VARCHAR(20));
ALTER TABLE constraint_demo ADD CONSTRAINT pk_constraint_demo PRIMARY KEY(demo_id);
-- UNIQUE
ALTER TABLE constraint_demo ADD CONSTRAINT uq_constraint_demo_code UNIQUE(demo_code);
-- NOT NULL (via MODIFY, since MySQL has no ADD CONSTRAINT ... NOT NULL)
ALTER TABLE constraint_demo MODIFY demo_code VARCHAR(20) NOT NULL;
-- DEFAULT
ALTER TABLE constraint_demo ALTER COLUMN demo_code SET DEFAULT 'UNASSIGNED';
-- CHECK
ALTER TABLE constraint_demo ADD CONSTRAINT chk_constraint_demo_id CHECK(demo_id>0);
-- FOREIGN KEY (references units, so add a column to hold the reference)
ALTER TABLE constraint_demo ADD unit_id INT;
ALTER TABLE constraint_demo
 ADD CONSTRAINT fk_constraint_demo_unit
 FOREIGN KEY(unit_id) REFERENCES units(unit_id);
-- Dropping constraints (name-based)
ALTER TABLE constraint_demo DROP FOREIGN KEY fk_constraint_demo_unit;
ALTER TABLE constraint_demo DROP CHECK chk_constraint_demo_id;
ALTER TABLE constraint_demo DROP INDEX uq_constraint_demo_code;
ALTER TABLE constraint_demo DROP PRIMARY KEY;
 
-- Inspecting constraints
SHOW CREATE TABLE personnel;
SELECT constraint_name,constraint_type,table_name
FROM information_schema.table_constraints
WHERE table_schema='indian_army_db';
 
DROP TABLE constraint_demo;
-- ------------------------------------------------------------
-- AGGREGATE FUNCTIONS
-- ------------------------------------------------------------
SELECT COUNT(*) AS total_personnel FROM personnel;
SELECT SUM(quantity) AS total_equipment FROM equipment;
SELECT AVG(monthly_salary) AS average_salary FROM ranks;
SELECT MIN(monthly_salary) AS minimum_salary FROM ranks;
SELECT MAX(monthly_salary) AS maximum_salary FROM ranks;

-- ------------------------------------------------------------
-- JOINS
-- ------------------------------------------------------------
-- INNER JOIN(returns only matching records)
SELECT p.full_name,r.rank_name FROM personnel p
INNER JOIN ranks r ON p.rank_id=r.rank_id;

-- LEFT JOIN(returns all records from left table and matching records from right table)
SELECT u.unit_name,COUNT(p.personnel_id) AS personnel_count
FROM units u LEFT JOIN personnel p ON u.unit_id=p.unit_id
GROUP BY u.unit_id,u.unit_name;

-- RIGHT JOIN
SELECT u.unit_name,p.full_name
FROM personnel p RIGHT JOIN units u ON p.unit_id=u.unit_id;

-- FULL OUTER JOIN (MySQL workaround via UNION)(return all records from both the tables)
SELECT p.full_name,u.unit_name
FROM personnel p LEFT JOIN units u ON p.unit_id=u.unit_id
UNION
SELECT p.full_name,u.unit_name
FROM personnel p RIGHT JOIN units u ON p.unit_id=u.unit_id;

-- CROSS JOIN (limited, otherwise 120 x 15 = 1800 rows)(do every possible combinations)
SELECT p.full_name,u.unit_name
FROM personnel p CROSS JOIN units u LIMIT 20;

-- ------------------------------------------------------------
-- SUBQUERIES
-- ------------------------------------------------------------
-- SINGLE-ROW SUBQUERY
SELECT full_name,rank_id FROM personnel
WHERE rank_id=(SELECT rank_id FROM ranks WHERE rank_name='Major');

-- MULTI-ROW SUBQUERY: IN
SELECT full_name,unit_id FROM personnel
WHERE unit_id IN(SELECT unit_id FROM units WHERE command_id=3);

-- MULTI-ROW SUBQUERY: ANY
SELECT rank_name,monthly_salary FROM ranks
WHERE monthly_salary>ANY(
 SELECT monthly_salary FROM ranks WHERE rank_category='Other Rank'
);

-- MULTI-ROW SUBQUERY: ALL
SELECT rank_name,monthly_salary FROM ranks
WHERE monthly_salary>ALL(
 SELECT monthly_salary FROM ranks WHERE rank_category='Other Rank'
);

-- SECOND HIGHEST SALARY
SELECT MAX(monthly_salary) AS second_highest_salary
FROM ranks
WHERE monthly_salary<(SELECT MAX(monthly_salary) FROM ranks);

SELECT rank_name,monthly_salary FROM ranks
WHERE monthly_salary=(
 SELECT MAX(monthly_salary) FROM ranks
 WHERE monthly_salary<(SELECT MAX(monthly_salary) FROM ranks)
);

-- CORRELATED SUBQUERY: personnel earning above their unit's average rank pay_level
SELECT p.full_name,p.unit_id,r.pay_level
FROM personnel p JOIN ranks r ON p.rank_id=r.rank_id
WHERE r.pay_level > (
  SELECT AVG(r2.pay_level)
  FROM personnel p2 JOIN ranks r2 ON p2.rank_id=r2.rank_id
  WHERE p2.unit_id=p.unit_id
);

-- ------------------------------------------------------------
-- CASE EXPRESSIONS
-- ------------------------------------------------------------
-- SIMPLE CASE
SELECT full_name,service_status,
CASE service_status
 WHEN 'Active' THEN 'Currently Serving'
 WHEN 'Leave' THEN 'On Leave'
 WHEN 'Training' THEN 'Under Training'
 WHEN 'Retired' THEN 'Retired'
 ELSE 'Other'
END AS status_description
FROM personnel;

-- SEARCHED CASE
SELECT full_name,rank_id,
CASE
 WHEN rank_id IN(1,2) THEN 'Junior Officer'
 WHEN rank_id IN(3,4,5) THEN 'Senior Officer'
 WHEN rank_id IN(9,10) THEN 'JCO'
 WHEN rank_id IN(6,7,8) THEN 'Other Rank'
 ELSE 'Unknown'
END AS rank_group
FROM personnel;

-- CASE WITH ORDER BY
SELECT full_name,service_status FROM personnel
ORDER BY CASE
 WHEN service_status='Active' THEN 1
 WHEN service_status='Training' THEN 2
 WHEN service_status='Leave' THEN 3
 WHEN service_status='Retired' THEN 4
 ELSE 5 END;

-- ------------------------------------------------------------
-- WINDOW FUNCTIONS
-- ------------------------------------------------------------
-- OVER()
SELECT full_name,COUNT(*) OVER() AS total_personnel FROM personnel;

-- PARTITION BY
SELECT full_name,unit_id,
COUNT(*) OVER(PARTITION BY unit_id) AS unit_strength
FROM personnel;

-- WINDOW ORDER BY
SELECT full_name,date_of_enlistment,
ROW_NUMBER() OVER(ORDER BY date_of_enlistment) AS service_sequence
FROM personnel;

-- ROW_NUMBER
SELECT full_name,rank_id,
ROW_NUMBER() OVER(ORDER BY rank_id DESC) AS row_number_value
FROM personnel;

-- RANK
SELECT rank_name,monthly_salary,
RANK() OVER(ORDER BY monthly_salary DESC) AS salary_rank
FROM ranks;

-- DENSE_RANK
SELECT rank_name,monthly_salary,
DENSE_RANK() OVER(ORDER BY monthly_salary DESC) AS dense_salary_rank
FROM ranks;

-- LAG
SELECT full_name,date_of_enlistment,
LAG(date_of_enlistment) OVER(ORDER BY date_of_enlistment) AS previous_enlistment
FROM personnel;

-- LEAD
SELECT full_name,date_of_enlistment,
LEAD(date_of_enlistment) OVER(ORDER BY date_of_enlistment) AS next_enlistment
FROM personnel;

-- FIRST_VALUE
SELECT full_name,date_of_enlistment,
FIRST_VALUE(full_name) OVER(ORDER BY date_of_enlistment) AS earliest_joiner
FROM personnel;

-- LAST_VALUE
SELECT full_name,date_of_enlistment,
LAST_VALUE(full_name) OVER(
 ORDER BY date_of_enlistment
 ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
) AS latest_joiner
FROM personnel;

-- Top scorer per training course using RANK()
SELECT * FROM (
  SELECT p.full_name,tc.course_name,pt.score,
  RANK() OVER(PARTITION BY tc.course_id ORDER BY pt.score DESC) AS course_rank
  FROM personnel_training pt
  JOIN personnel p ON pt.personnel_id=p.personnel_id
  JOIN training_courses tc ON pt.course_id=tc.course_id
) ranked
WHERE course_rank=1;

-- ------------------------------------------------------------
-- TRIGGERS: demonstrated on a scratch table (does not touch project data)
-- ------------------------------------------------------------
CREATE TABLE trigger_demo(
 demo_id INT AUTO_INCREMENT PRIMARY KEY,
 demo_name VARCHAR(50),
 demo_value INT
);

CREATE TABLE trigger_audit(
 audit_id INT AUTO_INCREMENT PRIMARY KEY,
 action_name VARCHAR(30),
 demo_id INT,
 old_value INT,
 new_value INT,
 action_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DELIMITER $$

CREATE TRIGGER trg_before_insert_demo
BEFORE INSERT ON trigger_demo
FOR EACH ROW
BEGIN
 IF NEW.demo_value<0 THEN SET NEW.demo_value=0; END IF;
END$$

CREATE TRIGGER trg_after_insert_demo
AFTER INSERT ON trigger_demo
FOR EACH ROW
BEGIN
 INSERT INTO trigger_audit(action_name,demo_id,new_value)
 VALUES('AFTER INSERT',NEW.demo_id,NEW.demo_value);
END$$

CREATE TRIGGER trg_before_update_demo
BEFORE UPDATE ON trigger_demo
FOR EACH ROW
BEGIN
 IF NEW.demo_value<0 THEN SET NEW.demo_value=0; END IF;
END$$

CREATE TRIGGER trg_after_update_demo
AFTER UPDATE ON trigger_demo
FOR EACH ROW
BEGIN
 INSERT INTO trigger_audit(action_name,demo_id,old_value,new_value)
 VALUES('AFTER UPDATE',NEW.demo_id,OLD.demo_value,NEW.demo_value);
END$$

CREATE TRIGGER trg_before_delete_demo
BEFORE DELETE ON trigger_demo
FOR EACH ROW
BEGIN
 INSERT INTO trigger_audit(action_name,demo_id,old_value)
 VALUES('BEFORE DELETE',OLD.demo_id,OLD.demo_value);
END$$

CREATE TRIGGER trg_after_delete_demo
AFTER DELETE ON trigger_demo
FOR EACH ROW
BEGIN
 INSERT INTO trigger_audit(action_name,demo_id,old_value)
 VALUES('AFTER DELETE',OLD.demo_id,OLD.demo_value);
END$$
DELIMITER ;

SHOW TRIGGERS FROM indian_army_db;

INSERT INTO trigger_demo(demo_name,demo_value) VALUES('Test A',100);
INSERT INTO trigger_demo(demo_name,demo_value) VALUES('Test B',-20);
UPDATE trigger_demo SET demo_value=150 WHERE demo_name='Test A';
DELETE FROM trigger_demo WHERE demo_name='Test B';
SELECT * FROM trigger_demo;
SELECT * FROM trigger_audit;

-- ------------------------------------------------------------
-- STORED PROCEDURES
-- ------------------------------------------------------------
DELIMITER $$

CREATE PROCEDURE show_all_personnel()
BEGIN
 SELECT service_no,full_name,trade,service_status FROM personnel;
END$$
DELIMITER ;

CALL show_all_personnel();

DELIMITER $$

CREATE PROCEDURE get_personnel_by_unit(IN p_unit_id INT)
BEGIN
 SELECT p.service_no,p.full_name,r.rank_name,u.unit_name,p.trade,p.service_status
 FROM personnel p
 INNER JOIN ranks r ON p.rank_id=r.rank_id
 INNER JOIN units u ON p.unit_id=u.unit_id
 WHERE p.unit_id=p_unit_id
 ORDER BY r.pay_level DESC;
END$$
DELIMITER ;

CALL get_personnel_by_unit(1);

-- STORED PROCEDURE: unit-wise training performance summary
DELIMITER $$

CREATE PROCEDURE unit_training_summary(IN p_unit_id INT)
BEGIN
 SELECT u.unit_name, tc.course_name, COUNT(*) AS attempts,
        ROUND(AVG(pt.score),2) AS avg_score,
        SUM(CASE WHEN pt.result='Fail' THEN 1 ELSE 0 END) AS failures
 FROM personnel p
 JOIN units u ON p.unit_id=u.unit_id
 JOIN personnel_training pt ON p.personnel_id=pt.personnel_id
 JOIN training_courses tc ON pt.course_id=tc.course_id
 WHERE p.unit_id=p_unit_id
 GROUP BY u.unit_name, tc.course_name;
END$$
DELIMITER ;

CALL unit_training_summary(1);