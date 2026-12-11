use LmsDev


--task 01
SELECT
    c.Code                              AS Code,
    UPPER(c.Title)                      AS "Course Title",
    d.Name                              AS Department,
    CAST(c.CreditHours AS INT)          AS "Credit Hours",
    CAST(c.Price AS DECIMAL(10, 2))     AS Price
FROM academic.Courses AS c
INNER JOIN [academic].[Departments] AS d ON d.Id = c.DepartmentId
WHERE c.IsActive = 1
order by c.Price DESC, c.Code ASC;


--task 02
SELECT
    d.Code          AS "Dept Code",
    d.Name          AS Department,
    c.Code          AS "Course Code",
    ISNULL(c.Title, 'No Courses Available')    AS Course
FROM academic.Departments AS d
LEFT JOIN [academic].[Courses] AS c ON c.DepartmentId = d.Id
order by d.Name ASC, Course ASC;


--Task 03
SELECT
    sp.StudentNumber         AS "Student No",
    CONCAT(u.FirstName, N' ', u.LastName)    AS "Full Name",
    u.Email      AS Email,
    ISNULL(u.PhoneNumber, 'Not Provided')   AS Phone,
    sp.AdmissionDate      AS Admitted,
    DATEDIFF(DAY, sp.AdmissionDate, CAST(SYSUTCDATETIME() AS DATE))   AS "Days Since Admission",
    CAST(sp.CurrentGpa AS DECIMAL(3, 2))    AS GPA
FROM [identity].[StudentProfiles] AS sp
INNER JOIN [identity].Users AS u ON u.Id = sp.UserId
ORDER BY sp.AdmissionDate DESC, sp.StudentNumber ASC;

--task 04
SELECT
    c.Code,
    c.Title                              AS Course,
    CAST(c.CreditHours AS INT)           AS "Credit Hours",
    c.Price      AS Price
FROM academic.Courses AS c
WHERE c.IsActive = 1
  AND NOT EXISTS (
      SELECT 1
      FROM content.CourseModules AS m
      WHERE m.CourseId = c.Id
  )
ORDER BY CAST(c.CreditHours AS INT) DESC, c.Title ASC;



--task 05
SELECT
    sp.StudentNumber             AS "Student No",
    i.InvoiceNumber              AS Invoice,
    i.TotalAmount                  AS Total,
    i.PaidAmount                    AS Paid,
    CAST(i.TotalAmount - i.PaidAmount AS DECIMAL(12, 2))    AS Remaining,
    CONVERT(VARCHAR(16), i.DueAtUtc, 120)                   AS "Due (Utc)",
    DATEDIFF(DAY, SYSUTCDATETIME(), i.DueAtUtc)             AS "Days Until Due"
FROM [finance].[Invoices] AS i
INNER JOIN [identity].[StudentProfiles] AS sp ON sp.Id = i.StudentId
WHERE i.TotalAmount > i.PaidAmount
ORDER BY (i.TotalAmount - i.PaidAmount) DESC, i.InvoiceNumber ASC;


--task 06
SELECT
    i.InvoiceNumber           AS Invoice,
    i.TotalAmount      AS "Invoice Total",
    ISNULL(p.Amount, 0)   AS Payment,
    CONVERT(VARCHAR(16), p.PaidAtUtc, 120)                  AS "Paid At (Utc)",
    CASE WHEN p.Id IS NULL THEN 'No Qualifying Payment'
         ELSE 'Payment Recorded' END                        AS Status
FROM finance.Invoices AS i
LEFT JOIN finance.Payments AS p
       ON p.InvoiceId = i.Id
      AND p.Amount >= 500
ORDER BY i.InvoiceNumber ASC, p.PaidAtUtc DESC;


--task 07
SELECT
    c.Title         AS Course,
    CONCAT(c.Code, '-', s.SectionCode)          AS Section,
    t.Name          AS Term,
    s.Capacity           AS Seats,
    DATEDIFF(DAY, t.StartDate, t.EndDate)        AS "Term Length (Days)"
FROM delivery.Sections AS s
INNER JOIN academic.Courses AS c ON c.Id = s.CourseId
INNER JOIN delivery.AcademicTerms AS t ON t.Id = s.TermId
WHERE c.IsActive = 1
ORDER BY t.StartDate DESC, Section ASC;


--task 08
SELECT
    sp.StudentNumber          AS "Student No",
    CONCAT(u.FirstName, N' ', u.LastName)       AS "Full Name",
    s.SectionCode        AS Section,
    CONVERT(VARCHAR(16), e.EnrolledAtUtc, 120)      AS "Enrolled At Utc",
    e.FinalScore         AS "Final Score",
    ISNULL(e.FinalGrade, 'Pending')        AS Grade
FROM [delivery].[Enrollments] AS e
INNER JOIN [identity].[StudentProfiles] AS sp ON sp.Id = e.StudentId
INNER JOIN [identity].[Users] AS u ON u.Id = sp.UserId
INNER JOIN [delivery].[Sections] AS s ON s.Id = e.SectionId
ORDER BY e.FinalScore DESC, sp.StudentNumber ASC;


-- Task 09
SELECT
    c.Title        AS Course,
    m.Title         AS Module,
    l.Title         AS Lesson,
    ISNULL(l.EstimatedMinutes, 0)     AS Minutes,
    CASE WHEN m.Id IS NULL   THEN 'Module Missing'
         WHEN l.Id IS NULL  THEN 'Lesson Missing'
         WHEN l.IsPublished = 1  THEN 'Ready'
         ELSE 'Draft' END      AS Status
FROM [academic].[Courses] AS c
LEFT JOIN [content].[CourseModules] AS m ON m.CourseId = c.Id
LEFT JOIN [content].[Lessons] AS l ON l.ModuleId = m.Id
ORDER BY c.Title ASC, m.SortOrder ASC, l.SortOrder ASC;


--task 10
SELECT
    ip.EmployeeNumber          AS "Employee No",
    CONCAT(u.FirstName,' ', u.LastName)     AS Instructor,
    ip.AcademicTitle       AS Title,
    c.Title            AS Course,
    s.SectionCode      AS Section,
    DATEDIFF(MONTH, ip.HireDate, SYSUTCDATETIME())   AS "Months of Service",
    CASE WHEN si.IsPrimary = 1 THEN 'Lead Instructor'
         WHEN si.IsPrimary = 0 THEN 'Supporting Instructor' END    AS Responsibility
FROM [identity].InstructorProfiles AS ip
INNER JOIN [identity].Users AS u ON u.Id = ip.UserId
LEFT JOIN delivery.SectionInstructors AS si ON si.InstructorId = ip.Id
LEFT JOIN delivery.Sections AS s ON s.Id = si.SectionId
LEFT JOIN academic.Courses AS c ON c.Id = s.CourseId
order by ip.HireDate ASC, Instructor ASC, Section ASC;


--task 11
SELECT
    sp.StudentNumber           AS "Student No",
    CONCAT(u.FirstName, N' ', u.LastName)    AS Name,
    c.Code             AS Code,
    c.Title          AS Course,
    s.SectionCode        AS Section,
    c.PassingScore     AS "Pass Mark",
    e.FinalScore     AS Score,
    CAST(e.FinalScore - c.PassingScore AS DECIMAL(5, 2))       AS Difference,
    CASE WHEN e.FinalScore IS NULL   THEN 'Pending'
         WHEN e.FinalScore >= c.PassingScore   THEN 'Passed'
         ELSE 'Failed' END         AS Result
FROM [delivery].[Enrollments] AS e
INNER JOIN [identity].[StudentProfiles] AS sp ON sp.Id = e.StudentId
INNER JOIN  [identity].[Users] AS u ON u.Id = sp.UserId
INNER JOIN [delivery].[Sections] AS s ON s.Id = e.SectionId
INNER JOIN [academic].[Courses] AS c ON c.Id = s.CourseId
order by c.Title ASC, e.FinalScore DESC, sp.StudentNumber ASC;


--task 12
SELECT
    c.Title        AS Course,
    s.SectionCode     AS Section,
    s.Capacity          AS Capacity,
    COUNT(*)     AS "Seats Taken",
    s.Capacity - COUNT(*)      AS "Seats Left",
    CAST(100.0 * COUNT(*) / NULLIF(s.Capacity, 0) AS DECIMAL(12, 2))    AS Occupancy
FROM [delivery].[Sections] AS s
INNER JOIN [academic].[Courses] AS c ON c.Id = s.CourseId
INNER JOIN [delivery].[Enrollments] AS e ON e.SectionId = s.Id
INNER JOIN [ref].[EnrollmentStatuses] AS es ON es.Id = e.EnrollmentStatusId
WHERE c.IsActive = 1
  AND es.CountsTowardCapacity = 1
group by s.Id, c.Id, c.Title, s.SectionCode, s.Capacity
Having COUNT(*) >= 20
ORDER BY Occupancy DESC, Section ASC;


--task 13
SELECT
    c.Code        AS Code,
    c.Title        AS Course,
    COUNT(*)       AS Graded,
    MAX(e.FinalScore)     AS Highest,
    MIN(e.FinalScore)      AS Lowest,
    AVG(e.FinalScore)     AS Average,
    SUM(CASE WHEN e.FinalScore >= c.PassingScore THEN 1 else 0 end)   AS Passed,
    SUM(CASE WHEN e.FinalScore <  c.PassingScore THEN 1 else 0 end)   AS Failed
FROM academic.Courses AS c
INNER JOIN delivery.Sections AS s ON s.CourseId = c.Id
INNER JOIN delivery.Enrollments AS e ON e.SectionId = s.Id
WHERE c.IsActive = 1
  AND e.FinalScore IS NOT NULL
GROUP BY c.Id, c.Code, c.Title, c.PassingScore
HAVING COUNT(*) >= 10
   AND AVG(e.FinalScore) >= 85
ORDER BY Average DESC, Code ASC;



--task 14
SELECT
    YEAR(e.EnrolledAtUtc)     AS Year,
    MONTH(e.EnrolledAtUtc)     AS MonthNumber,
    DATENAME(MONTH, e.EnrolledAtUtc)    AS Month,
    COUNT(*)      AS Enrollments,
    COUNT(DISTINCT e.StudentId)     AS Students,
    COUNT(DISTINCT s.CourseId)      AS Courses
FROM delivery.Enrollments AS e
INNER JOIN delivery.Sections AS s ON s.Id = e.SectionId
WHERE e.EnrolledAtUtc >= DATEFROMPARTS(YEAR(SYSUTCDATETIME()), 1, 1)
  AND e.EnrolledAtUtc <  DATEFROMPARTS(YEAR(SYSUTCDATETIME()) + 1, 1, 1)
GROUP BY YEAR(e.EnrolledAtUtc), MONTH(e.EnrolledAtUtc), DATENAME(MONTH, e.EnrolledAtUtc)
HAVING COUNT(*) >= 20
ORDER BY Year ASC, MonthNumber ASC;



--task 15
SELECT
    c.Code     AS Code,
    c.Title       AS Course,
    c.Price      AS Price
FROM academic.Courses AS c
WHERE c.IsActive = 1
  AND c.Price > (SELECT AVG(c2.Price) FROM academic.Courses AS c2 WHERE c2.IsActive = 1)
ORDER BY c.Price DESC, c.Code ASC;



--task 16
SELECT
    c.Code         AS Code,
    c.Title         AS Course,
    CAST(c.CreditHours AS INT)       AS CreditHours,
    c.Price    AS Price
FROM academic.Courses AS c
WHERE c.IsActive = 1
  AND c.CreditHours IN
      (
          SELECT DISTINCT TOP (2) c2.CreditHours
          FROM academic.Courses AS c2
          WHERE c2.IsActive = 1
          ORDER BY c2.CreditHours DESC
      )
ORDER BY c.CreditHours DESC, c.Price DESC, c.Code ASC;



--task 17
SELECT
    c.Code       AS Code,
    c.Title      AS Course,
    CAST(c.CreditHours AS INT)       AS CreditHours,
    c.Price    AS Price
FROM academic.Courses AS c
WHERE c.IsActive = 1
  AND c.Price =
      (
          SELECT MAX(c2.Price)
          FROM academic.Courses AS c2
          WHERE c2.IsActive = 1
            AND c2.Price < (SELECT MAX(c3.Price) FROM academic.Courses AS c3 WHERE c3.IsActive = 1)
      )
ORDER BY c.CreditHours DESC, c.Title ASC, c.Code ASC;



--task 18
SELECT
    UPPER(d.Name)        AS Department,
    c.Code           AS Code,
    c.Title           AS Course,
    c.Price     AS Price
FROM academic.Courses AS c
INNER JOIN academic.Departments AS d ON d.Id = c.DepartmentId
WHERE c.IsActive = 1
  AND NOT EXISTS
      (
          SELECT 1
          FROM academic.Courses AS c2
          WHERE c2.DepartmentId = c.DepartmentId
            AND c2.IsActive = 1
            AND c2.Price > c.Price
      )
ORDER BY Department ASC, Course ASC, Code ASC;



--task 19
SELECT
    d.Name          AS Department,
    COUNT(*)         AS GradedCourses,
    CAST(AVG(ca.CourseAverage) AS DECIMAL(5, 2))        AS DepartmentAverage
FROM
(
    SELECT c.Id AS CourseId, c.DepartmentId, AVG(e.FinalScore) AS CourseAverage
    FROM academic.Courses AS c
    INNER JOIN delivery.Sections AS s ON s.CourseId = c.Id
    INNER JOIN delivery.Enrollments AS e ON e.SectionId = s.Id
    WHERE e.FinalScore IS NOT NULL
    GROUP BY c.Id, c.DepartmentId
) AS ca
INNER JOIN academic.Departments AS d ON d.Id = ca.DepartmentId
GROUP BY d.Id, d.Name
ORDER BY DepartmentAverage DESC, Department ASC;



--task 20
SET STATISTICS IO ON;
SET STATISTICS TIME ON;


-- Developer A
SELECT DISTINCT
    s.Id,
    s.StudentNumber
FROM [identity].StudentProfiles AS s
INNER JOIN delivery.Enrollments AS e
    ON e.StudentId = s.Id
ORDER BY s.StudentNumber, s.Id;

-- Developer B
SELECT
    s.Id,
    s.StudentNumber
FROM [identity].StudentProfiles AS s
WHERE EXISTS
(
    SELECT 1
    FROM delivery.Enrollments AS e
    WHERE e.StudentId = s.Id
)
ORDER BY s.StudentNumber, s.Id;


SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;


-- task 20.1 (proof) 
SELECT s.Id, s.StudentNumber
FROM [identity].StudentProfiles AS s
INNER JOIN delivery.Enrollments AS e ON e.StudentId = s.Id
EXCEPT
SELECT s.Id, s.StudentNumber
FROM [identity].StudentProfiles AS s
WHERE EXISTS (SELECT 1 FROM delivery.Enrollments AS e WHERE e.StudentId = s.Id);


SELECT s.Id, s.StudentNumber
FROM [identity].StudentProfiles AS s
WHERE EXISTS (SELECT 1 FROM delivery.Enrollments AS e WHERE e.StudentId = s.Id)
EXCEPT
SELECT s.Id, s.StudentNumber
FROM [identity].StudentProfiles AS s
INNER JOIN delivery.Enrollments AS e ON e.StudentId = s.Id;


