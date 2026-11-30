CREATE DATABASE CompanyDB;

USE CompanyDB;

go
CREATE SCHEMA Sales;
go

CREATE SEQUENCE Sales.EmployeeSequence
START WITH 1
INCREMENT BY 1;

CREATE TABLE Sales.employees
(
    employee_id INT PRIMARY KEY
        DEFAULT (NEXT VALUE FOR Sales.EmployeeSequence),

    first_name VARCHAR(50),

    last_name VARCHAR(50),

    salary DECIMAL(10,2)
);

ALTER TABLE Sales.employees
ADD hire_date DATE;

--Select all columns from the "employees" table.

SELECT *
FROM Sales.employees;
--Retrieve only the "first_name" and "last_name" columns from the "employees" table.

SELECT first_name, last_name
FROM Sales.employees;
--Retrieve "full name" as a one column from "first_name" and "last_name" columns from the "employees" table.

SELECT
    CONCAT(first_name, ' ', last_name)  full_name
FROM Sales.employees;
--Show the average salary of all employees. (Use AVG() function)

SELECT AVG(salary) AverageSalary
FROM Sales.employees;
--Select employees whose salary is greater than 50000.
SELECT *
FROM Sales.employees
WHERE salary > 50000;

--Retrieve employees hired in the year 2020.
SELECT *
FROM Sales.employees
WHERE YEAR([hire_date]) = 2020;
--List employees whose last names start with 'S'.
SELECT *
FROM Sales.employees
WHERE last_name LIKE 'S%';
--Display the top 10 highest-paid employees.
SELECT TOP 10 *
FROM Sales.employees
ORDER BY salary DESC;

--Find employees with salaries between 40000 and 60000.
SELECT *
FROM Sales.employees
WHERE salary BETWEEN 40000 AND 60000;

--Show employees with names containing the substring 'man'.
SELECT *
FROM Sales.employees
WHERE first_name LIKE '%man%'
   OR last_name LIKE '%man%';

--Display employees with a NULL value in the "hire_date" column.
SELECT *
FROM Sales.employees
WHERE [hire_date] IS NULL;

--Select employees with a salary in the set (40000, 45000, 50000).
SELECT *
FROM Sales.employees
WHERE salary IN (40000, 45000, 50000);

--Retrieve employees hired between '2020-01-01' and '2021-01-01'.
SELECT *
FROM Sales.employees
WHERE [hire_date] BETWEEN '2020-01-01' AND '2021-01-01';

--List employees with salaries in descending order.
SELECT *
FROM Sales.employees
ORDER BY salary DESC;

--Show the first 5 employees ordered by "last_name" in ascending order.
SELECT TOP 5 *
FROM Sales.employees
ORDER BY last_name ASC;

--Display employees with a salary greater than 55000 and hired in 2020.
SELECT *
FROM Sales.employees
WHERE salary > 55000
  AND YEAR([hire_date]) = 2020;

  --Select employees whose first name is 'John' or 'Jane'.
SELECT *
FROM Sales.employees
WHERE first_name IN ('John', 'Jane');

--Retrieve employees with a salary greater than the average salary.
SELECT *
FROM Sales.employees
WHERE salary > (
    SELECT AVG(salary)
    FROM Sales.employees);

--Display the 3rd to 7th highest-paid employees. (Use OFFSET and FETCH)
SELECT *
FROM Sales.employees
ORDER BY salary DESC
OFFSET 2 ROWS
FETCH NEXT 5 ROWS ONLY;

--List employees hired after '2021-01-01' in alphabetical order.
SELECT *
FROM Sales.employees
WHERE [hire_date] > '2021-01-01'
ORDER BY first_name ASC;

--Retrieve employees with a salary > 50000 and last name not starting with 'A'.
SELECT *
FROM Sales.employees
WHERE salary > 50000
  AND last_name NOT LIKE 'A%';

  --Display employees with a salary that is not NULL.
SELECT *
FROM Sales.employees
WHERE salary IS NOT NULL;

--Show employees with names containing 'e' or 'i' and a salary > 45000.

SELECT *
FROM Sales.employees
WHERE (
       first_name LIKE '%e%'
    OR first_name LIKE '%i%'
    OR last_name LIKE '%e%'
    OR last_name LIKE '%i%'
)
AND salary > 45000;

--Create a new table named "departments":
CREATE TABLE Sales.departments
(
    department_id INT PRIMARY KEY,

    department_name VARCHAR(100),

    manager_id INT,

    FOREIGN KEY (manager_id)
        REFERENCES Sales.employees(employee_id)
);

--Assign each employee to a department by creating a "department_id" column in "employees" and making it a foreign key referencing "departments".department_id.
ALTER TABLE Sales.employees
ADD department_id INT;

ALTER TABLE Sales.employees
ADD CONSTRAINT FK_Employees_Departments
FOREIGN KEY (department_id)
REFERENCES Sales.departments(department_id);

INSERT INTO Sales.departments
(department_id, department_name, manager_id)
VALUES
(1, 'IT', 1),
(2, 'HR', 2),
(3, 'Finance', 3);

UPDATE Sales.employees
SET [department_id] =
    CASE
        WHEN employee_id % 3 = 1 THEN 1
        WHEN employee_id % 3 = 2 THEN 2
        WHEN employee_id % 3 = 0 THEN 3
    END;

    --Retrieve all employees with their department names (Use INNER JOIN).
SELECT
    e.employee_id,
    e.first_name,
    e.last_name,
    e.salary,
    d.department_name
FROM Sales.employees e
INNER JOIN Sales.departments d
    ON e.department_id = d.department_id;

--Retrieve employees who don’t belong to any department (Use LEFT JOIN and check for NULL).
SELECT
    e.employee_id,
    e.first_name,
    e.last_name,
    e.department_id
FROM Sales.employees e
LEFT JOIN Sales.departments d
    ON e.department_id = d.department_id
WHERE d.department_id IS NULL;

--Show all departments and their employee count (Use JOIN and GROUP BY).
SELECT
    d.department_id,
    d.department_name,
    COUNT(e.employee_id) AS EmployeeCount
FROM Sales.departments d
LEFT JOIN Sales.employees e
    ON d.department_id = e.department_id
GROUP BY
    d.department_id,
    d.department_name;

--Retrieve the highest-paid employee in each department (Use JOIN and MAX(salary)).
SELECT
    d.department_name,
    e.employee_id,
    e.first_name,
    e.last_name,
    e.salary
FROM Sales.employees e
INNER JOIN Sales.departments d
    ON e.department_id = d.department_id
INNER JOIN
(
    SELECT
        department_id,
        MAX(salary)  MaxSalary
    FROM Sales.employees
    GROUP BY department_id
)  HighestSalary
    ON e.department_id = HighestSalary.department_id
    AND e.salary = HighestSalary.MaxSalary;

--1- Create a stored procedure named GetAllEmployees that selects all rows from Employees.

CREATE PROCEDURE Sales.GetAllEmployees
AS
BEGIN
    SELECT *
    FROM Sales.Employees;
END;
GO

--2- Create a stored procedure GetHighSalaryEmployees with one input parameter @MinSalary which Select all employees with Salary > @MinSalary
CREATE PROCEDURE Sales.GetHighSalaryEmployees
    @MinSalary DECIMAL(10,2)
AS
BEGIN
    SELECT *
    FROM Sales.Employees
    WHERE Salary > @MinSalary;
END;
GO

--3- Create AddEmployee SP with @FirstName, @LastName, @Salary which Insert a new row into Employees. 
CREATE PROCEDURE Sales.AddEmployee
    @FirstName VARCHAR(50),
    @LastName VARCHAR(50),
    @Salary DECIMAL(10,2)
AS
BEGIN
    INSERT INTO Sales.Employees
    (FirstName, LastName, Salary)
    VALUES
    (@FirstName, @LastName, @Salary);
END;
GO

--Create a table EmployeeLog(Id, EmployeeId, Action, ActionDate).
CREATE TABLE dbo.EmployeeLog
(
    Id INT PRIMARY KEY IDENTITY(1,1),

    EmployeeId INT,

    [Action] VARCHAR(50),

    ActionDate DATETIME2
);
GO

--create AFTER INSERT Trigger which Automatically log when a new employee is added.
CREATE TRIGGER dbo.TR_Employees_AfterInsert
ON dbo.Employees
AFTER INSERT
AS
BEGIN
    INSERT INTO dbo.EmployeeLog
    (EmployeeId, [Action], ActionDate)
    SELECT
        Id,
        'INSERT',
        GETDATE()
    FROM inserted;
END;
GO