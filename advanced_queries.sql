USE student_placement;

-- View examples.
SELECT *
FROM v_student_placement_summary
ORDER BY department, full_name;

SELECT *
FROM v_job_applicant_summary
ORDER BY applicant_count DESC, company_name, job_title;

-- Stored procedure: returns eligible students who have not already applied.
CALL GetEligibleStudents(1);

-- Trigger demonstration (commented out because the expected result is an error).
-- Job 6 is closed; running this insert should raise SQLSTATE 45000.
-- INSERT INTO applications (student_id, job_id, application_status, applied_at)
-- VALUES (4, 6, 'applied', CURRENT_DATE);

-- UPDATE and COMMIT demonstration. This sets a known value and is safe to rerun.
START TRANSACTION;
UPDATE students
SET phone = '9876500001'
WHERE student_id = 1;
COMMIT;

-- DELETE and ROLLBACK demonstration: the application is restored by ROLLBACK.
START TRANSACTION;
DELETE FROM applications
WHERE application_id = 11;
SELECT COUNT(*) AS rows_after_temporary_delete
FROM applications
WHERE application_id = 11;
ROLLBACK;
SELECT COUNT(*) AS rows_after_rollback
FROM applications
WHERE application_id = 11;

-- Index examples: inspect indexes created by schema.sql.
SHOW INDEX FROM students;
SHOW INDEX FROM jobs;
SHOW INDEX FROM applications;
