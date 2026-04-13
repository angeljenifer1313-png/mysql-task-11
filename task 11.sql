DELIMITER //

CREATE PROCEDURE add_employee_details(
    IN emp_name VARCHAR(50),
    IN emp_salary INT,
    IN emp_dept VARCHAR(50)
)
BEGIN
    INSERT INTO employees (name, salary, department)
    VALUES (emp_name, emp_salary, emp_dept);
END //

DELIMITER ;
DELIMITER //

CREATE PROCEDURE get_employee_count(OUT total INT)
BEGIN
    SELECT COUNT(*) INTO total FROM employees;
END //

DELIMITER ;
CALL get_employee_count(@count);
SELECT @count;
CREATE TABLE audit_log (
    id INT AUTO_INCREMENT PRIMARY KEY,
    action VARCHAR(50),
    emp_id INT,
    action_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
DELIMITER //

CREATE PROCEDURE log_employee_action(
    IN action_type VARCHAR(50),
    IN emp_id INT
)
BEGIN
    INSERT INTO audit_log (action, emp_id)
    VALUES (action_type, emp_id);
END //

DELIMITER ;
DELIMITER //

CREATE TRIGGER validate_salary
BEFORE INSERT ON employees
FOR EACH ROW
BEGIN
    IF NEW.salary <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Salary must be greater than 0';
    END IF;
END //

DELIMITER ;
CREATE TABLE update_log (
    id INT AUTO_INCREMENT PRIMARY KEY,
    emp_id INT,
    old_salary INT,
    new_salary INT,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
DELIMITER //

CREATE TRIGGER log_salary_update
AFTER UPDATE ON employees
FOR EACH ROW
BEGIN
    IF OLD.salary <> NEW.salary THEN
        INSERT INTO update_log (emp_id, old_salary, new_salary)
        VALUES (OLD.id, OLD.salary, NEW.salary);
    END IF;
END //

DELIMITER ;
DROP TRIGGER log_salary_update;