-- 1. CREATE DATABASE and USE
CREATE DATABASE University;
USE University;


-- 2. CREATE ALL TABLES (in correct order for foreign keys)
CREATE TABLE Departments (
    DepartmentID   INT         PRIMARY KEY,
    DepartmentName VARCHAR(100) NOT NULL
);

CREATE TABLE Students (
    StudentID      INT         PRIMARY KEY,
    FirstName      VARCHAR(50) NOT NULL,
    LastName       VARCHAR(50) NOT NULL,
    Email          VARCHAR(100) UNIQUE NOT NULL,
    BirthDate      DATE        NOT NULL,
    EnrollmentDate DATE        NOT NULL
);

CREATE TABLE Courses (
    CourseID     INT         PRIMARY KEY,
    CourseName   VARCHAR(100) NOT NULL,
    DepartmentID INT          NOT NULL,
    Credits      INT          NOT NULL,
    FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID)
);

CREATE TABLE Instructors (
    InstructorID INT          PRIMARY KEY,
    FirstName    VARCHAR(50)  NOT NULL,
    LastName     VARCHAR(50)  NOT NULL,
    Email        VARCHAR(100) UNIQUE NOT NULL,
    DepartmentID INT          NOT NULL,
    Salary       DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID)
);

CREATE TABLE Enrollments (
    EnrollmentID   INT PRIMARY KEY,
    StudentID      INT NOT NULL,
    CourseID       INT NOT NULL,
    EnrollmentDate DATE NOT NULL,
    FOREIGN KEY (StudentID) REFERENCES Students(StudentID),
    FOREIGN KEY (CourseID)  REFERENCES Courses(CourseID)
);

-- 3. INSERT DATA (Departments first due to foreign key)
INSERT INTO Departments (DepartmentID, DepartmentName) VALUES
(1, 'Computer Science'), (2, 'Mathematics'), (3, 'Physics'), 
(4, 'Electronics'), (5, 'Mechanical Engineering');



INSERT INTO Students (StudentID, FirstName, LastName, Email, BirthDate, EnrollmentDate) VALUES
(1, 'John',  'Doe',   'john.doe@email.com',    '2000-01-15', '2022-08-01'),
(2, 'Jane',  'Smith', 'jane.smith@email.com',  '1999-05-25', '2021-08-01'),
(3, 'Rahul', 'Sharma','rahul.sharma@univ.com', '2001-03-10', '2023-08-01'),
(4, 'Priya', 'Verma', 'priya.verma@univ.com',  '2002-07-19', '2024-01-10'),
(5, 'Aman',  'Kumar', 'aman.kumar@univ.com',   '2000-11-05', '2019-07-15');

INSERT INTO Courses (CourseID, CourseName, DepartmentID, Credits) VALUES
(101, 'Introduction to SQL', 1, 3), (102, 'Data Structures',     2, 4),
(103, 'Algorithms',          1, 3), (104, 'Linear Algebra',      2, 3),
(105, 'Database Systems',    1, 4);

INSERT INTO Instructors (InstructorID, FirstName, LastName, Email, DepartmentID, Salary) VALUES
(1, 'Alice', 'Johnson', 'alice.johnson@univ.com', 1, 90000.00),
(2, 'Bob',   'Lee',     'bob.lee@univ.com',       2, 85000.00),
(3, 'Meera', 'Singh',   'meera.singh@univ.com',   1, 95000.00),
(4, 'Vikas', 'Patel',   'vikas.patel@univ.com',   2, 80000.00),
(5, 'Sonal', 'Gupta',   'sonal.gupta@univ.com',   1, 88000.00);

INSERT INTO Enrollments (EnrollmentID, StudentID, CourseID, EnrollmentDate) VALUES
(1, 1, 101, '2022-08-01'), (2, 2, 102, '2021-08-01'),
(3, 3, 101, '2023-08-01'), (4, 4, 104, '2024-01-15'),
(5, 5, 105, '2019-07-20');



-- 1. CRUD Operations (Students example)

INSERT INTO Students (StudentID, FirstName, LastName, Email, BirthDate, EnrollmentDate)
VALUES (6, 'Neha', 'Rao', 'neha.rao@univ.com', '2003-02-11', '2024-08-01');

SELECT * FROM Students;

UPDATE Students SET Email = 'john.doe@univ.com' WHERE StudentID = 1;

DELETE FROM Students WHERE StudentID = 6;


-- 2. Students enrolled after 2022

SELECT * FROM Students WHERE YEAR(EnrollmentDate) > 2022;


-- 3. Courses of Mathematics department (LIMIT 5)

SELECT c.* FROM Courses c
JOIN Departments d ON c.DepartmentID = d.DepartmentID
WHERE d.DepartmentName = 'Mathematics';


-- 4. Students per course (showing ALL; change >1 to >5 when you have more data)

SELECT c.CourseID, c.CourseName, COUNT(e.StudentID) AS StudentCount
FROM Courses c
LEFT JOIN Enrollments e ON c.CourseID = e.CourseID
GROUP BY c.CourseID, c.CourseName;


-- 5. Students in BOTH SQL and Data Structures 

SELECT s.StudentID, s.FirstName, s.LastName
FROM Students s
WHERE s.StudentID IN (
    SELECT e.StudentID FROM Enrollments e JOIN Courses c ON e.CourseID = c.CourseID WHERE c.CourseName = 'Introduction to SQL'
)
AND s.StudentID IN (
    SELECT e.StudentID FROM Enrollments e JOIN Courses c ON e.CourseID = c.CourseID WHERE c.CourseName = 'Data Structures'
);


-- 6. Students in EITHER SQL OR Data Structures

SELECT DISTINCT s.StudentID, s.FirstName, s.LastName
FROM Students s
JOIN Enrollments e ON s.StudentID = e.StudentID
JOIN Courses c ON e.CourseID = c.CourseID
WHERE c.CourseName IN ('Introduction to SQL', 'Data Structures');


-- 7. Average credits of all courses

SELECT AVG(CAST(Credits AS FLOAT)) AS AvgCredits FROM Courses;


-- 8. Max salary in Computer Science department

SELECT MAX(i.Salary) AS MaxSalary
FROM Instructors i
JOIN Departments d ON i.DepartmentID = d.DepartmentID
WHERE d.DepartmentName = 'Computer Science';


-- 9. Students count per department

SELECT d.DepartmentName, COUNT(DISTINCT e.StudentID) AS StudentCount
FROM Departments d
LEFT JOIN Courses c ON d.DepartmentID = c.DepartmentID
LEFT JOIN Enrollments e ON c.CourseID = e.CourseID
GROUP BY d.DepartmentName;


-- 10. INNER JOIN: students and courses

SELECT s.FirstName, s.LastName, c.CourseName
FROM Students s
JOIN Enrollments e ON s.StudentID = e.StudentID
JOIN Courses c ON e.CourseID = c.CourseID;


-- 11. LEFT JOIN: all students + courses

SELECT s.FirstName, s.LastName, c.CourseName
FROM Students s
LEFT JOIN Enrollments e ON s.StudentID = e.StudentID
LEFT JOIN Courses c ON e.CourseID = c.CourseID;


-- 12. Students in courses with >10 students 

SELECT DISTINCT s.StudentID, s.FirstName, s.LastName
FROM Students s
JOIN Enrollments e ON s.StudentID = e.StudentID
WHERE e.CourseID IN (
    SELECT CourseID FROM Enrollments GROUP BY CourseID HAVING COUNT(StudentID) > 10
);


-- 13. Extract year from EnrollmentDate

SELECT StudentID, FirstName, LastName, YEAR(EnrollmentDate) AS EnrollmentYear
FROM Students;


-- 14. Concatenate instructor name

SELECT CONCAT(FirstName, ' ', LastName) AS FullName, Email, DepartmentID
FROM Instructors;

-- 15. Running total of enrollments

SELECT EnrollmentID, StudentID, CourseID, EnrollmentDate,
       COUNT(*) OVER (ORDER BY EnrollmentDate, EnrollmentID) AS RunningTotal
FROM Enrollments;


-- 16. Senior/Junior label (>4 years = Senior)

SELECT s.FirstName, s.LastName, s.EnrollmentDate,
       CASE 
           WHEN TIMESTAMPDIFF(YEAR, s.EnrollmentDate, NOW()) > 4 
           THEN 'Senior'
           ELSE 'Junior' 
       END AS Level
FROM Students s;
