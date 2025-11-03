CREATE DATABASE data_cleaning;
USE data_cleaning;

CREATE TABLE employees_dirty (
    id INT,
    name VARCHAR(50),
    age INT,
    department VARCHAR(50),
    salary DECIMAL(10,2),
    join_date VARCHAR(20),
    city VARCHAR(50)
);
SELECT * FROM employees_dirty;

#REMOVING DUPLICATE ROWS
SELECT name,age,department,salary,join_date,city,COUNT(*)
FROM employees_dirty
GROUP BY name,age,department,salary,join_date,city
HAVING COUNT(*)>1;

DELETE e1
FROM employees_dirty e1
JOIN employees_dirty e2
ON e1.name=e2.name
and e1.age=e2.age
and e1.department=e2.department
and e1.salary=e2.salary
and e1.join_date=e2.join_date
and e1.city=e2.city
WHERE e1.id>e2.id;

#HANDLING MISSING VALUES
SELECT *
FROM employees_dirty
WHERE age IS NULL or age='' or salary IS NULL or salary='';

UPDATE employees_dirty
SET age=(
  SELECT avg_age
  FROM(
    SELECT ROUND(AVG(age)) AS avg_age
    FROM employees_dirty
    WHERE age IS NOT NULL
  )AS temp
)
WHERE age IS NULL;

UPDATE employees_dirty
SET salary=(
  SELECT salary
  FROM(
    SELECT ROUND(AVG(salary)) AS salary
    FROM employees_dirty
    WHERE salary IS NOT NULL
  )AS temp
)
WHERE salary IS NULL;

#FIX INCONSISTENT CASES
UPDATE employees_dirty
SET city=CONCAT(
UPPER(LEFT(city,1)),
LOWER(SUBSTRING(city,2))
);
UPDATE employees_dirty
SET name=CONCAT(
UPPER(LEFT(name,1)),
LOWER(SUBSTRING(name,2))
);

#FIXING TYPOS
UPDATE employees_dirty
SET department='Finance'
WHERE department='Finanace';

UPDATE employees_dirty
SET city='San Francisco'
WHERE city='San Fransico';

#PARSING DATA TYPES IN CORRECT FORMAT
SELECT id, join_date
FROM employees_dirty
WHERE join_date LIKE '%/%';

UPDATE employees_dirty
SET join_date=DATE_FORMAT(
    STR_TO_DATE(join_date, '%Y/%m/%d'),
    '%Y-%m-%d'
)
WHERE join_date LIKE '%/%';

ALTER TABLE employees_dirty
MODIFY join_date DATE;

#REMOVE TRAILING SPACES
UPDATE employees_dirty
SET name=trim(name),
department=trim(department),
city=trim(city);

#STANDARDIZE SALARY FORMAT
UPDATE employees_dirty
SET salary=ROUND(salary,2);
ALTER TABLE employees_dirty
MODIFY salary DECIMAL(10,2);

