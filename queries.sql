USE student_placement;

-- Basic SELECT, WHERE, and ORDER BY.
SELECT student_id, full_name, department, cgpa
FROM students
WHERE cgpa >= 8.00
ORDER BY cgpa DESC, full_name;

-- INNER JOIN: applications with student, job, and company details.
SELECT
    s.full_name,
    c.company_name,
    j.job_title,
    a.application_status
FROM applications AS a
INNER JOIN students AS s ON s.student_id = a.student_id
INNER JOIN jobs AS j ON j.job_id = a.job_id
INNER JOIN companies AS c ON c.company_id = j.company_id
ORDER BY c.company_name, s.full_name;

-- LEFT JOIN: retain students who have not applied to any job.
SELECT s.student_id, s.full_name, a.application_id
FROM students AS s
LEFT JOIN applications AS a ON a.student_id = s.student_id
ORDER BY s.student_id, a.application_id;

-- RIGHT JOIN: retain companies even if they have no jobs.
SELECT c.company_name, j.job_title
FROM jobs AS j
RIGHT JOIN companies AS c ON c.company_id = j.company_id
ORDER BY c.company_name, j.job_title;

-- Find students eligible for a job: CGPA, graduation year, all required skills,
-- and no existing application must match.
SET @job_id = 1;
SELECT s.student_id, s.full_name, s.cgpa, s.graduation_year
FROM students AS s
JOIN jobs AS j ON j.job_id = @job_id
WHERE j.job_status = 'open'
  AND s.cgpa >= j.min_cgpa
  AND s.graduation_year BETWEEN j.min_graduation_year AND j.max_graduation_year
  AND NOT EXISTS (
      SELECT 1
      FROM job_required_skills AS required_skill
      WHERE required_skill.job_id = j.job_id
        AND NOT EXISTS (
            SELECT 1
            FROM student_skills AS student_skill
            WHERE student_skill.student_id = s.student_id
              AND student_skill.skill_id = required_skill.skill_id
        )
  )
  AND NOT EXISTS (
      SELECT 1
      FROM applications AS existing_application
      WHERE existing_application.student_id = s.student_id
        AND existing_application.job_id = j.job_id
  )
ORDER BY s.cgpa DESC, s.full_name;

-- Students who applied to each company.
SELECT
    c.company_name,
    s.student_id,
    s.full_name,
    j.job_title,
    a.application_status
FROM companies AS c
JOIN jobs AS j ON j.company_id = c.company_id
JOIN applications AS a ON a.job_id = j.job_id
JOIN students AS s ON s.student_id = a.student_id
ORDER BY c.company_name, s.full_name;

-- Companies tied for the highest number of distinct applicants.
SELECT applicant_totals.company_name, applicant_totals.applicant_count
FROM (
    SELECT c.company_id, c.company_name, COUNT(DISTINCT a.student_id) AS applicant_count
    FROM companies AS c
    LEFT JOIN jobs AS j ON j.company_id = c.company_id
    LEFT JOIN applications AS a ON a.job_id = j.job_id
    GROUP BY c.company_id, c.company_name
) AS applicant_totals
WHERE applicant_totals.applicant_count = (
    SELECT MAX(company_counts.applicant_count)
    FROM (
        SELECT COUNT(DISTINCT a.student_id) AS applicant_count
        FROM companies AS c
        LEFT JOIN jobs AS j ON j.company_id = c.company_id
        LEFT JOIN applications AS a ON a.job_id = j.job_id
        GROUP BY c.company_id
    ) AS company_counts
);

-- Department-wise placement statistics. Placement means at least one accepted offer.
SELECT
    s.department,
    COUNT(DISTINCT s.student_id) AS total_students,
    COUNT(DISTINCT CASE WHEN a.application_status = 'accepted' THEN s.student_id END)
        AS placed_students,
    ROUND(
        100.0 * COUNT(DISTINCT CASE WHEN a.application_status = 'accepted' THEN s.student_id END)
        / NULLIF(COUNT(DISTINCT s.student_id), 0),
        2
    ) AS placement_percentage
FROM students AS s
LEFT JOIN applications AS a ON a.student_id = s.student_id
GROUP BY s.department
ORDER BY placement_percentage DESC, s.department;

-- Overall placement percentage.
SELECT
    COUNT(*) AS total_students,
    COUNT(placed_students.student_id) AS placed_students,
    ROUND(
        100.0 * COUNT(placed_students.student_id) / NULLIF(COUNT(*), 0),
        2
    ) AS placement_percentage
FROM students AS s
LEFT JOIN (
    SELECT DISTINCT student_id
    FROM applications
    WHERE application_status = 'accepted'
) AS placed_students ON placed_students.student_id = s.student_id;

-- Students who have not received an offer (neither offered nor accepted).
SELECT s.student_id, s.full_name, s.department
FROM students AS s
WHERE NOT EXISTS (
    SELECT 1
    FROM applications AS a
    WHERE a.student_id = s.student_id
      AND a.application_status IN ('offered', 'accepted')
)
ORDER BY s.department, s.full_name;

-- Aggregate functions: COUNT, SUM, AVG, MAX, and MIN for accepted packages.
SELECT
    COUNT(DISTINCT a.student_id) AS students_with_accepted_offers,
    SUM(j.package_lpa) AS sum_of_accepted_packages_lpa,
    ROUND(AVG(j.package_lpa), 2) AS average_package_lpa,
    MAX(j.package_lpa) AS highest_package_lpa,
    MIN(j.package_lpa) AS lowest_package_lpa
FROM applications AS a
JOIN jobs AS j ON j.job_id = a.job_id
WHERE a.application_status = 'accepted';

-- GROUP BY: application counts and status breakdown by company.
SELECT
    c.company_name,
    COUNT(a.application_id) AS total_applications,
    COALESCE(SUM(a.application_status = 'accepted'), 0) AS accepted_applications
FROM companies AS c
LEFT JOIN jobs AS j ON j.company_id = c.company_id
LEFT JOIN applications AS a ON a.job_id = j.job_id
GROUP BY c.company_id, c.company_name
ORDER BY total_applications DESC, c.company_name;

-- Correlated subquery: students whose CGPA is above their department average.
SELECT s.student_id, s.full_name, s.department, s.cgpa
FROM students AS s
WHERE s.cgpa > (
    SELECT AVG(peer.cgpa)
    FROM students AS peer
    WHERE peer.department = s.department
)
ORDER BY s.department, s.cgpa DESC;

-- Non-correlated subquery: jobs paying above the overall average package.
SELECT job_id, job_title, package_lpa
FROM jobs
WHERE package_lpa > (SELECT AVG(package_lpa) FROM jobs)
ORDER BY package_lpa DESC;
