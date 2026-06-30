-- 1. Which employees belong to which departments? Display employee ID, login ID, job title, and department name.
SELECT 
    e.BusinessEntityID, 
    e.LoginID, 
    e.JobTitle, 
    d.Name AS DepartmentName
FROM HumanResources_Employee e
INNER JOIN HumanResources_EmployeeDepartmentHistory edh 
    ON e.BusinessEntityID = edh.BusinessEntityID
INNER JOIN HumanResources_Department d 
    ON edh.DepartmentID = d.DepartmentID
WHERE edh.EndDate IS NULL;


-- 2. Find the total number of employees in each Department Group.
SELECT 
    d.GroupName, 
    COUNT(e.BusinessEntityID) AS NumberOfEmployees
FROM HumanResources_Employee e
INNER JOIN HumanResources_EmployeeDepartmentHistory edh 
    ON e.BusinessEntityID = edh.BusinessEntityID
INNER JOIN HumanResources_Department d 
    ON edh.DepartmentID = d.DepartmentID
WHERE edh.EndDate IS NULL
GROUP BY d.GroupName;

-- 3. List all employees along with their current pay rate and the frequency of their pay.
SELECT 
    e.BusinessEntityID, 
    e.JobTitle, 
    eph.Rate, 
    eph.PayFrequency
FROM HumanResources_Employee e
INNER JOIN HumanResources_EmployeePayHistory eph 
    ON e.BusinessEntityID = eph.BusinessEntityID
WHERE eph.RateChangeDate = (
    SELECT MAX(RateChangeDate) 
    FROM HumanResources_EmployeePayHistory 
    WHERE BusinessEntityID = e.BusinessEntityID
);

-- 4. Identify employees who have switched departments in the past. Display their name, old department, and new department.
SELECT 
    p.FirstName, 
    p.LastName, 
    d_old.Name AS OldDepartment, 
    d_new.Name AS CurrentDepartment
FROM HumanResources_EmployeeDepartmentHistory edh1
INNER JOIN HumanResources_EmployeeDepartmentHistory edh2 
    ON edh1.BusinessEntityID = edh2.BusinessEntityID AND edh1.EndDate = edh2.StartDate
INNER JOIN HumanResources_Department d_old 
    ON edh1.DepartmentID = d_old.DepartmentID
INNER JOIN HumanResources_Department d_new 
    ON edh2.DepartmentID = d_new.DepartmentID
INNER JOIN Person_Person p 
    ON edh1.BusinessEntityID = p.BusinessEntityID;
    
    -- 5. Calculate the average vacation hours and sick leave hours for each department.
SELECT 
    d.Name AS DepartmentName, 
    AVG(e.VacationHours) AS AvgVacationHours, 
    AVG(e.SickLeaveHours) AS AvgSickLeaveHours
FROM HumanResources_Employee e
INNER JOIN HumanResources_EmployeeDepartmentHistory edh 
    ON e.BusinessEntityID = edh.BusinessEntityID
INNER JOIN HumanResources_Department d 
    ON edh.DepartmentID = d.DepartmentID
WHERE edh.EndDate IS NULL
GROUP BY d.Name;

-- 6. Find the top 5 highest-paid employees. Display their full name, job title, and hourly rate.
SELECT 
    p.FirstName, 
    p.LastName, 
    e.JobTitle, 
    eph.Rate
FROM HumanResources_Employee e
INNER JOIN Person_Person p 
    ON e.BusinessEntityID = p.BusinessEntityID
INNER JOIN HumanResources_EmployeePayHistory eph 
    ON e.BusinessEntityID = eph.BusinessEntityID
ORDER BY eph.Rate DESC
LIMIT 5;

-- 7. List all departments that currently do not have any employees assigned to them.
SELECT 
    d.DepartmentID, 
    d.Name AS DepartmentName
FROM HumanResources_Department d
LEFT JOIN HumanResources_EmployeeDepartmentHistory edh 
    ON d.DepartmentID = edh.DepartmentID AND edh.EndDate IS NULL
WHERE edh.BusinessEntityID IS NULL;

-- 8. Extract a directory of all corporate employees with their job titles, email addresses, and phone numbers.
SELECT 
    p.FirstName, 
    p.LastName, 
    e.JobTitle, 
    ea.EmailAddress, 
    ph.PhoneNumber
FROM HumanResources_Employee e
INNER JOIN Person_Person p 
    ON e.BusinessEntityID = p.BusinessEntityID
LEFT JOIN Person_EmailAddress ea 
    ON p.BusinessEntityID = ea.BusinessEntityID
LEFT JOIN Person_PersonPhone ph 
    ON p.BusinessEntityID = ph.BusinessEntityID;

-- 9. Which shift does each Production Technician work? Display employee ID, name, shift name, and shift times.
SELECT 
    e.BusinessEntityID, 
    p.FirstName, 
    p.LastName, 
    s.Name AS ShiftName, 
    s.StartTime, 
    s.EndTime
FROM HumanResources_Employee e
INNER JOIN Person_Person p 
    ON e.BusinessEntityID = p.BusinessEntityID
INNER JOIN HumanResources_EmployeeDepartmentHistory edh 
    ON e.BusinessEntityID = edh.BusinessEntityID
INNER JOIN HumanResources_Shift s 
    ON edh.ShiftID = s.ShiftID
WHERE e.JobTitle LIKE 'Production Technician%' AND edh.EndDate IS NULL;

-- 10. Find the total number of job candidates associated with each department.
SELECT 
    d.Name AS DepartmentName, 
    COUNT(jc.JobCandidateID) AS TotalCandidates
FROM HumanResources_Department d
INNER JOIN HumanResources_JobCandidate jc 
    ON d.DepartmentID = jc.DepartmentID
GROUP BY d.Name;

-- 11. Retrieve the names of employees who earn more than the average rate of the entire company.
SELECT 
    p.FirstName, 
    p.LastName, 
    eph.Rate
FROM HumanResources_Employee e
INNER JOIN Person_Person p 
    ON e.BusinessEntityID = p.BusinessEntityID
INNER JOIN HumanResources_EmployeePayHistory eph 
    ON e.BusinessEntityID = eph.BusinessEntityID
WHERE eph.Rate > (SELECT AVG(Rate) FROM HumanResources_EmployeePayHistory);

-- 12. Map out the standard business address details (City, State, and Country) for every employee.
SELECT 
    p.FirstName, 
    p.LastName, 
    a.City, 
    sp.Name AS StateProvince, 
    cr.Name AS CountryRegion
FROM HumanResources_Employee e
INNER JOIN Person_Person p 
    ON e.BusinessEntityID = p.BusinessEntityID
INNER JOIN Person_BusinessEntityAddress bea 
    ON e.BusinessEntityID = bea.BusinessEntityID
INNER JOIN Person_Address a 
    ON bea.AddressID = a.AddressID
INNER JOIN Person_StateProvince sp 
    ON a.StateProvinceID = sp.StateProvinceID
INNER JOIN Person_CountryRegion cr 
    ON sp.CountryRegionCode = cr.CountryRegionCode;

-- 13. Compare gender distribution (Count of Male vs Female) across different corporate departments.
SELECT 
    d.Name AS DepartmentName,
    SUM(CASE WHEN e.Gender = 'M' THEN 1 ELSE 0 END) AS MaleCount,
    SUM(CASE WHEN e.Gender = 'F' THEN 1 ELSE 0 END) AS FemaleCount
FROM HumanResources_Employee e
INNER JOIN HumanResources_EmployeeDepartmentHistory edh 
    ON e.BusinessEntityID = edh.BusinessEntityID
INNER JOIN HumanResources_Department d 
    ON edh.DepartmentID = d.DepartmentID
WHERE edh.EndDate IS NULL
GROUP BY d.Name;

-- 14. List out employees who have a marital status of 'Single' but have accrued more vacation hours than the average married employee.
SELECT 
    p.FirstName, 
    p.LastName, 
    e.VacationHours
FROM HumanResources_Employee e
INNER JOIN Person_Person p 
    ON e.BusinessEntityID = p.BusinessEntityID
WHERE e.MaritalStatus = 'S' 
  AND e.VacationHours > (
      SELECT AVG(VacationHours) 
      FROM HumanResources_Employee 
      WHERE MaritalStatus = 'M'
  );

-- 15. Determine the organizational tenure of active employees by showing their department, hire date, and name, sorted by longest-serving first.
SELECT 
    d.Name AS DepartmentName, 
    p.FirstName, 
    p.LastName, 
    e.HireDate,
    DATEDIFF(CURRENT_DATE(), e.HireDate) AS DaysEmployed
FROM HumanResources_Employee e
INNER JOIN Person_Person p 
    ON e.BusinessEntityID = p.BusinessEntityID
INNER JOIN HumanResources_EmployeeDepartmentHistory edh 
    ON e.BusinessEntityID = edh.BusinessEntityID
INNER JOIN HumanResources_Department d 
    ON edh.DepartmentID = d.DepartmentID
WHERE e.CurrentFlag = 1 AND edh.EndDate IS NULL
ORDER BY e.HireDate ASC;

