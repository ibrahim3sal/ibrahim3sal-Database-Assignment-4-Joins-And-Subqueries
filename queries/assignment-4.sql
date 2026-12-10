USE LmsTrainingLab;
GO
-- Task 01
SELECT
    c.Code AS Code,
    c.Title AS Title,
    d.Name AS Department,
    c.CreditHours AS CreditHours,
    c.Price AS Price
FROM academic.Courses AS c
INNER JOIN academic.Departments AS d
    ON d.Id = c.DepartmentId
WHERE c.IsActive = 1
ORDER BY
    c.Price DESC,
    c.Code ASC;

-- Task 02
SELECT
    d.Code AS DeptCode,
    d.Name AS Department,
    c.Code AS CourseCode,
    COALESCE(c.Title, N'No Courses Available') AS Course
FROM academic.Departments AS d
LEFT JOIN academic.Courses AS c
    ON c.DepartmentId = d.Id
ORDER BY
    d.Name ASC,
    c.Title ASC;

-- Task 03
SELECT
    sp.StudentNumber AS StudentNo,
    CONCAT_WS(N' ', u.FirstName, u.LastName) AS FullName,
    u.Email AS Email,
    COALESCE(NULLIF(LTRIM(RTRIM(u.PhoneNumber)), N''), N'Not Provided') AS Phone,
    sp.AdmissionDate AS Admitted,
    DATEDIFF(DAY, sp.AdmissionDate, CAST(SYSUTCDATETIME() AS DATE)) AS DaysSinceAdmission,
    sp.CurrentGpa AS GPA
FROM [identity].StudentProfiles AS sp
INNER JOIN [identity].Users AS u
    ON u.Id = sp.UserId
ORDER BY
    sp.AdmissionDate DESC,
    sp.StudentNumber DESC;

-- Task 04
SELECT
    c.Code AS Code,
    c.Title AS Course,
    c.CreditHours AS CreditHours,
    c.Price AS Price
FROM academic.Courses AS c
LEFT JOIN content.CourseModules AS cm
    ON cm.CourseId = c.Id
WHERE c.IsActive = 1
  AND cm.Id IS NULL
ORDER BY
    c.CreditHours DESC,
    c.Title ASC;

-- Task 05
SELECT
    sp.StudentNumber AS StudentNo,
    inv.InvoiceNumber AS Invoice,
    inv.TotalAmount AS Total,
    inv.PaidAmount AS Paid,
    (inv.TotalAmount - inv.PaidAmount) AS Remaining,
    inv.DueAtUtc AS DueUtc,
    DATEDIFF(DAY, SYSUTCDATETIME(), inv.DueAtUtc) AS DaysUntilDue
FROM finance.Invoices AS inv
INNER JOIN [identity].StudentProfiles AS sp
    ON sp.Id = inv.StudentId
WHERE (inv.TotalAmount - inv.PaidAmount) > 0
ORDER BY
    Remaining DESC,
    inv.InvoiceNumber ASC;

-- Task 06
SELECT
    inv.InvoiceNumber AS Invoice,
    inv.TotalAmount AS InvoiceTotal,
    COALESCE(p.Amount, CAST(0.00 AS decimal(18, 2))) AS Payment,
    p.PaidAtUtc AS PaidAtUtc,
    CASE
        WHEN p.Id IS NOT NULL THEN N'Payment Recorded'
        ELSE N'No Qualifying Payment'
    END AS Status
FROM finance.Invoices AS inv
LEFT JOIN finance.Payments AS p
    ON p.InvoiceId = inv.Id
   AND p.Amount >= 500
ORDER BY
    inv.InvoiceNumber ASC,
    p.PaidAtUtc DESC;

-- Task 07
SELECT
    c.Title AS Course,
    CONCAT(c.Code, N'-', s.SectionCode) AS Section,
    t.Name AS Term,
    s.Capacity AS Seats,
    DATEDIFF(DAY, t.StartDate, t.EndDate) AS TermLengthDays
FROM delivery.Sections AS s
INNER JOIN academic.Courses AS c
    ON c.Id = s.CourseId
INNER JOIN delivery.AcademicTerms AS t
    ON t.Id = s.TermId
WHERE c.IsActive = 1
ORDER BY
    t.StartDate DESC,
    Section ASC;

-- Task 08
SELECT
    sp.StudentNumber AS StudentNo,
    CONCAT_WS(N' ', u.FirstName, u.LastName) AS FullName,
    s.SectionCode AS Section,
    e.EnrolledAtUtc AS EnrolledAtUtc,
    e.FinalScore AS FinalScore,
    COALESCE(NULLIF(LTRIM(RTRIM(e.FinalGrade)), N''), N'Pending') AS Grade
FROM delivery.Enrollments AS e
INNER JOIN [identity].StudentProfiles AS sp
    ON sp.Id = e.StudentId
INNER JOIN [identity].Users AS u
    ON u.Id = sp.UserId
INNER JOIN delivery.Sections AS s
    ON s.Id = e.SectionId
ORDER BY
    e.FinalScore DESC,
    sp.StudentNumber ASC;

-- Task 09
SELECT
    c.Title AS Course,
    cm.Title AS Module,
    l.Title AS Lesson,
    COALESCE(l.EstimatedMinutes, 0) AS Minutes,
    CASE
        WHEN cm.Id IS NULL THEN N'Module Missing'
        WHEN l.Id IS NULL THEN N'Lesson Missing'
        WHEN l.IsPublished = 0 THEN N'Draft'
        ELSE N'Ready'
    END AS Status
FROM academic.Courses AS c
LEFT JOIN content.CourseModules AS cm
    ON cm.CourseId = c.Id
LEFT JOIN content.Lessons AS l
    ON l.ModuleId = cm.Id
ORDER BY
    c.Title ASC,
    cm.SortOrder ASC,
    l.SortOrder ASC;

-- Task 10
SELECT
    ip.EmployeeNumber AS EmployeeNo,
    CONCAT_WS(N' ', u.FirstName, u.LastName) AS Instructor,
    ip.AcademicTitle AS Title,
    c.Title AS Course,
    s.SectionCode AS Section,
    DATEDIFF(MONTH, ip.HireDate, CAST(SYSUTCDATETIME() AS DATE)) AS MonthsOfService,
    CASE
        WHEN si.IsPrimary = 1 THEN N'Lead Instructor'
        ELSE N'Supporting Instructor'
    END AS Responsibility
FROM delivery.SectionInstructors AS si
INNER JOIN [identity].InstructorProfiles AS ip
    ON ip.Id = si.InstructorId
INNER JOIN [identity].Users AS u
    ON u.Id = ip.UserId
INNER JOIN delivery.Sections AS s
    ON s.Id = si.SectionId
INNER JOIN academic.Courses AS c
    ON c.Id = s.CourseId
ORDER BY
    ip.HireDate ASC,
    Instructor ASC;

-- Task 11
SELECT
    sp.StudentNumber AS StudentNo,
    CONCAT_WS(N' ', u.FirstName, u.LastName) AS Name,
    c.Code AS Code,
    c.Title AS Course,
    s.SectionCode AS Section,
    c.PassingScore AS PassMark,
    e.FinalScore AS Score,
    CASE
        WHEN e.FinalScore IS NULL THEN NULL
        ELSE e.FinalScore - c.PassingScore
    END AS Difference,
    CASE
        WHEN e.FinalScore IS NULL THEN N'Pending'
        WHEN e.FinalScore >= c.PassingScore THEN N'Passed'
        ELSE N'Failed'
    END AS Result
FROM delivery.Enrollments AS e
INNER JOIN [identity].StudentProfiles AS sp
    ON sp.Id = e.StudentId
INNER JOIN [identity].Users AS u
    ON u.Id = sp.UserId
INNER JOIN delivery.Sections AS s
    ON s.Id = e.SectionId
INNER JOIN academic.Courses AS c
    ON c.Id = s.CourseId
ORDER BY
    c.Title ASC,
    e.FinalScore DESC;

-- Task 12
SELECT
    c.Code AS Code,
    c.Title AS Course,
    s.SectionCode AS Section,
    t.Name AS Term,
    COUNT(e.Id) AS EnrolledSeats,
    s.Capacity AS Capacity
FROM delivery.Sections AS s
INNER JOIN academic.Courses AS c
    ON c.Id = s.CourseId
INNER JOIN delivery.AcademicTerms AS t
    ON t.Id = s.TermId
INNER JOIN delivery.Enrollments AS e
    ON e.SectionId = s.Id
INNER JOIN ref.EnrollmentStatuses AS es
    ON es.Id = e.EnrollmentStatusId
WHERE c.IsActive = 1
  AND es.CountsTowardCapacity = 1
GROUP BY
    c.Code,
    c.Title,
    s.SectionCode,
    t.Name,
    s.Capacity
HAVING COUNT(e.Id) >= 20
ORDER BY
    EnrolledSeats DESC,
    c.Code ASC,
    s.SectionCode ASC;

-- Task 12
WITH SeatCounts AS (
    SELECT
        e.SectionId,
        COUNT(*) AS SeatsTaken
    FROM delivery.Enrollments AS e
    INNER JOIN ref.EnrollmentStatuses AS es
        ON es.Id = e.EnrollmentStatusId
    WHERE es.CountsTowardCapacity = 1
    GROUP BY e.SectionId
    HAVING COUNT(*) >= 20
)
SELECT
    c.Title AS Course,
    s.SectionCode AS Section,
    s.Capacity AS Capacity,
    sc.SeatsTaken AS SeatsTaken,
    CAST(s.Capacity AS int) - sc.SeatsTaken AS SeatsLeft,
    CAST(
        CASE
            WHEN s.Capacity > 0
                THEN (CAST(sc.SeatsTaken AS decimal(18, 4)) / CAST(s.Capacity AS decimal(18, 4))) * 100.0
            ELSE NULL
        END
        AS decimal(10, 2)
    ) AS OccupancyPercent
FROM delivery.Sections AS s
INNER JOIN academic.Courses AS c
    ON c.Id = s.CourseId
INNER JOIN SeatCounts AS sc
    ON sc.SectionId = s.Id
WHERE c.IsActive = 1
ORDER BY
    CASE WHEN s.Capacity > 0 THEN 0 ELSE 1 END ASC,
    OccupancyPercent DESC,
    s.SectionCode ASC;

-- Task 13
WITH CourseGrades AS (
    SELECT
        c.Id AS CourseId,
        c.Code,
        c.Title AS Course,
        c.PassingScore,
        e.FinalScore
    FROM academic.Courses AS c
    INNER JOIN delivery.Sections AS s
        ON s.CourseId = c.Id
    INNER JOIN delivery.Enrollments AS e
        ON e.SectionId = s.Id
    WHERE c.IsActive = 1
      AND e.FinalScore IS NOT NULL
)
SELECT
    Code,
    Course,
    COUNT(*) AS Graded,
    CAST(MAX(FinalScore) AS decimal(10, 2)) AS Highest,
    CAST(MIN(FinalScore) AS decimal(10, 2)) AS Lowest,
    CAST(AVG(CAST(FinalScore AS decimal(18, 4))) AS decimal(10, 2)) AS [Average],
    SUM(CASE WHEN FinalScore >= PassingScore THEN 1 ELSE 0 END) AS Passed,
    SUM(CASE WHEN FinalScore < PassingScore THEN 1 ELSE 0 END) AS Failed
FROM CourseGrades
GROUP BY
    CourseId,
    Code,
    Course,
    PassingScore
HAVING
    COUNT(*) >= 10
    AND AVG(CAST(FinalScore AS decimal(18, 4))) >= 85.0
ORDER BY
    [Average] DESC,
    Code ASC;

-- Task 14
SELECT
    YEAR(e.EnrolledAtUtc) AS [Year],
    MONTH(e.EnrolledAtUtc) AS MonthNumber,
    DATENAME(MONTH, e.EnrolledAtUtc) AS MonthName,
    COUNT(*) AS Enrollments,
    COUNT(DISTINCT e.StudentId) AS Students,
    COUNT(DISTINCT s.CourseId) AS Courses
FROM delivery.Enrollments AS e
INNER JOIN delivery.Sections AS s
    ON s.Id = e.SectionId
WHERE YEAR(e.EnrolledAtUtc) = YEAR(SYSUTCDATETIME())
GROUP BY
    YEAR(e.EnrolledAtUtc),
    MONTH(e.EnrolledAtUtc),
    DATENAME(MONTH, e.EnrolledAtUtc)
HAVING COUNT(*) >= 20
ORDER BY
    [Year] ASC,
    MonthNumber ASC;

-- Task 15
SELECT
    c.Code,
    c.Title,
    CAST(c.Price AS decimal(10, 2)) AS Price
FROM academic.Courses AS c
WHERE c.IsActive = 1
  AND CAST(c.Price AS decimal(18, 4)) > (
      SELECT AVG(CAST(inner_c.Price AS decimal(18, 4)))
      FROM academic.Courses AS inner_c
      WHERE inner_c.IsActive = 1
  )
ORDER BY
    c.Price DESC,
    c.Code ASC;

-- Task 16
SELECT
    c.Code AS Code,
    c.Title AS Course,
    c.CreditHours AS CreditHours,
    c.Price AS Price
FROM academic.Courses AS c
WHERE c.IsActive = 1
  AND c.CreditHours IN (
      SELECT TOP (2) t.CreditHours
      FROM (
          SELECT DISTINCT c2.CreditHours
          FROM academic.Courses AS c2
          WHERE c2.IsActive = 1
      ) AS t
      ORDER BY t.CreditHours DESC
  )
ORDER BY
    c.CreditHours DESC,
    c.Price DESC,
    c.Code ASC;

-- Task 17
SELECT
    c.Code AS Code,
    c.Title AS Course,
    c.CreditHours AS CreditHours,
    c.Price AS Price
FROM academic.Courses AS c
WHERE c.IsActive = 1
  AND c.Price = (
      SELECT MAX(p.Price)
      FROM (
          SELECT DISTINCT c2.Price
          FROM academic.Courses AS c2
          WHERE c2.IsActive = 1
      ) AS p
      WHERE p.Price < (
          SELECT MAX(c3.Price)
          FROM academic.Courses AS c3
          WHERE c3.IsActive = 1
      )
  )
ORDER BY
    c.CreditHours DESC,
    c.Title ASC,
    c.Code ASC;

-- Task 18
SELECT
    d.Name AS Department,
    c.Code AS Code,
    c.Title AS Course,
    c.Price AS Price
FROM academic.Courses AS c
INNER JOIN academic.Departments AS d
    ON d.Id = c.DepartmentId
WHERE c.IsActive = 1
  AND c.Price = (
      SELECT MAX(c2.Price)
      FROM academic.Courses AS c2
      WHERE c2.IsActive = 1
        AND c2.DepartmentId = c.DepartmentId
  )
ORDER BY
    d.Name ASC,
    c.Title ASC,
    c.Code ASC;

-- Task 19
SELECT
    ca.Department AS Department,
    COUNT(*) AS GradedCourses,
    CAST(AVG(ca.CourseAvgScore) AS DECIMAL(10, 2)) AS DepartmentAverage
FROM (
    SELECT
        d.Id AS DepartmentId,
        d.Name AS Department,
        c.Id AS CourseId,
        AVG(CAST(e.FinalScore AS DECIMAL(10, 4))) AS CourseAvgScore
    FROM academic.Departments AS d
    INNER JOIN academic.Courses AS c
        ON c.DepartmentId = d.Id
    INNER JOIN delivery.Sections AS sec
        ON sec.CourseId = c.Id
    INNER JOIN delivery.Enrollments AS e
        ON e.SectionId = sec.Id
    WHERE e.FinalScore IS NOT NULL
    GROUP BY
        d.Id,
        d.Name,
        c.Id
) AS ca
GROUP BY
    ca.DepartmentId,
    ca.Department
ORDER BY
    DepartmentAverage DESC,
    Department ASC;


USE LmsTrainingLab;
GO

SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

-- Developer A
SELECT DISTINCT
    s.Id,
    s.StudentNumber
FROM [identity].StudentProfiles AS s
INNER JOIN delivery.Enrollments AS e
    ON e.StudentId = s.Id
ORDER BY s.StudentNumber, s.Id;
GO

-- 2) Developer B
SELECT
    s.Id,
    s.StudentNumber
FROM [identity].StudentProfiles AS s
WHERE EXISTS (
    SELECT 1
    FROM delivery.Enrollments AS e
    WHERE e.StudentId = s.Id
)
ORDER BY s.StudentNumber, s.Id;


-- Run 1 (A -> B)
SELECT DISTINCT s.Id, s.StudentNumber
FROM [identity].StudentProfiles AS s
INNER JOIN delivery.Enrollments AS e ON e.StudentId = s.Id
ORDER BY s.StudentNumber, s.Id;
GO
SELECT s.Id, s.StudentNumber
FROM [identity].StudentProfiles AS s
WHERE EXISTS (SELECT 1 FROM delivery.Enrollments AS e WHERE e.StudentId = s.Id)
ORDER BY s.StudentNumber, s.Id;
GO

-- Run 2 (B -> A)
SELECT s.Id, s.StudentNumber
FROM [identity].StudentProfiles AS s
WHERE EXISTS (SELECT 1 FROM delivery.Enrollments AS e WHERE e.StudentId = s.Id)
ORDER BY s.StudentNumber, s.Id;
GO
SELECT DISTINCT s.Id, s.StudentNumber
FROM [identity].StudentProfiles AS s
INNER JOIN delivery.Enrollments AS e ON e.StudentId = s.Id
ORDER BY s.StudentNumber, s.Id;
GO

-- Run 3 (A -> B)
SELECT DISTINCT s.Id, s.StudentNumber
FROM [identity].StudentProfiles AS s
INNER JOIN delivery.Enrollments AS e ON e.StudentId = s.Id
ORDER BY s.StudentNumber, s.Id;
GO
SELECT s.Id, s.StudentNumber
FROM [identity].StudentProfiles AS s
WHERE EXISTS (SELECT 1 FROM delivery.Enrollments AS e WHERE e.StudentId = s.Id)
ORDER BY s.StudentNumber, s.Id;
GO

-- Run 4 (B -> A)
SELECT s.Id, s.StudentNumber
FROM [identity].StudentProfiles AS s
WHERE EXISTS (SELECT 1 FROM delivery.Enrollments AS e WHERE e.StudentId = s.Id)
ORDER BY s.StudentNumber, s.Id;
GO
SELECT DISTINCT s.Id, s.StudentNumber
FROM [identity].StudentProfiles AS s
INNER JOIN delivery.Enrollments AS e ON e.StudentId = s.Id
ORDER BY s.StudentNumber, s.Id;
GO

-- Run 5 (A -> B)
SELECT DISTINCT s.Id, s.StudentNumber
FROM [identity].StudentProfiles AS s
INNER JOIN delivery.Enrollments AS e ON e.StudentId = s.Id
ORDER BY s.StudentNumber, s.Id;
GO
SELECT s.Id, s.StudentNumber
FROM [identity].StudentProfiles AS s
WHERE EXISTS (SELECT 1 FROM delivery.Enrollments AS e WHERE e.StudentId = s.Id)
ORDER BY s.StudentNumber, s.Id;
GO
