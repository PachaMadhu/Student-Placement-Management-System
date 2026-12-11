CREATE DATABASE IF NOT EXISTS student_placement;
USE student_placement;

-- Drop dependent tables first so this script can rebuild the project schema.
DROP TABLE IF EXISTS applications;
DROP TABLE IF EXISTS job_required_skills;
DROP TABLE IF EXISTS student_skills;
DROP TABLE IF EXISTS jobs;
DROP TABLE IF EXISTS skills;
DROP TABLE IF EXISTS companies;
DROP TABLE IF EXISTS students;

CREATE TABLE students (
    student_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    phone VARCHAR(25),
    department VARCHAR(80) NOT NULL,
    graduation_year YEAR NOT NULL,
    cgpa DECIMAL(4, 2) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_students_cgpa CHECK (cgpa BETWEEN 0.00 AND 10.00)
);

CREATE TABLE companies (
    company_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    company_name VARCHAR(120) NOT NULL UNIQUE,
    industry VARCHAR(80) NOT NULL,
    website VARCHAR(255)
);

CREATE TABLE skills (
    skill_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    skill_name VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE jobs (
    job_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    company_id INT UNSIGNED NOT NULL,
    job_title VARCHAR(120) NOT NULL,
    location VARCHAR(100) NOT NULL,
    package_lpa DECIMAL(6, 2) NOT NULL,
    min_cgpa DECIMAL(4, 2) NOT NULL DEFAULT 0.00,
    min_graduation_year YEAR NOT NULL,
    max_graduation_year YEAR NOT NULL,
    job_status ENUM('open', 'closed') NOT NULL DEFAULT 'open',
    posted_at DATE NOT NULL,
    CONSTRAINT fk_jobs_company
        FOREIGN KEY (company_id) REFERENCES companies(company_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_jobs_package CHECK (package_lpa > 0),
    CONSTRAINT chk_jobs_min_cgpa CHECK (min_cgpa BETWEEN 0.00 AND 10.00),
    CONSTRAINT chk_jobs_graduation_years
        CHECK (min_graduation_year <= max_graduation_year)
);

CREATE TABLE student_skills (
    student_id INT UNSIGNED NOT NULL,
    skill_id INT UNSIGNED NOT NULL,
    proficiency ENUM('beginner', 'intermediate', 'advanced') NOT NULL DEFAULT 'intermediate',
    PRIMARY KEY (student_id, skill_id),
    CONSTRAINT fk_student_skills_student
        FOREIGN KEY (student_id) REFERENCES students(student_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_student_skills_skill
        FOREIGN KEY (skill_id) REFERENCES skills(skill_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE job_required_skills (
    job_id INT UNSIGNED NOT NULL,
    skill_id INT UNSIGNED NOT NULL,
    PRIMARY KEY (job_id, skill_id),
    CONSTRAINT fk_job_skills_job
        FOREIGN KEY (job_id) REFERENCES jobs(job_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_job_skills_skill
        FOREIGN KEY (skill_id) REFERENCES skills(skill_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE applications (
    application_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    student_id INT UNSIGNED NOT NULL,
    job_id INT UNSIGNED NOT NULL,
    application_status ENUM('applied', 'shortlisted', 'rejected', 'offered', 'accepted')
        NOT NULL DEFAULT 'applied',
    applied_at DATE NOT NULL,
    notes VARCHAR(500),
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uq_application_student_job UNIQUE (student_id, job_id),
    CONSTRAINT fk_applications_student
        FOREIGN KEY (student_id) REFERENCES students(student_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_applications_job
        FOREIGN KEY (job_id) REFERENCES jobs(job_id)
        ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE INDEX idx_students_department_year
    ON students (department, graduation_year);
CREATE INDEX idx_jobs_company_status
    ON jobs (company_id, job_status);
CREATE INDEX idx_applications_job_status
    ON applications (job_id, application_status);
CREATE INDEX idx_applications_student_status
    ON applications (student_id, application_status);

DELIMITER //

CREATE TRIGGER trg_applications_open_job_insert
BEFORE INSERT ON applications
FOR EACH ROW
BEGIN
    DECLARE v_job_status VARCHAR(10);

    SELECT job_status
    INTO v_job_status
    FROM jobs
    WHERE job_id = NEW.job_id;

    IF v_job_status IS NULL OR v_job_status <> 'open' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Applications can only be submitted to open jobs';
    END IF;
END//

CREATE TRIGGER trg_applications_open_job_update
BEFORE UPDATE ON applications
FOR EACH ROW
BEGIN
    DECLARE v_job_status VARCHAR(10);

    SELECT job_status
    INTO v_job_status
    FROM jobs
    WHERE job_id = NEW.job_id;

    IF NEW.job_id <> OLD.job_id
       AND (v_job_status IS NULL OR v_job_status <> 'open') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Applications can only be moved to open jobs';
    END IF;
END//

CREATE PROCEDURE GetEligibleStudents(IN p_job_id INT UNSIGNED)
BEGIN
    SELECT s.student_id, s.full_name, s.department, s.cgpa, s.graduation_year
    FROM students AS s
    JOIN jobs AS j ON j.job_id = p_job_id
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
END//

DELIMITER ;

CREATE VIEW v_student_placement_summary AS
SELECT
    s.student_id,
    s.full_name,
    s.department,
    COUNT(DISTINCT a.application_id) AS application_count,
    COUNT(DISTINCT CASE
        WHEN a.application_status IN ('offered', 'accepted') THEN a.application_id
    END) AS offers_received,
    COUNT(DISTINCT CASE
        WHEN a.application_status = 'accepted' THEN a.application_id
    END) AS accepted_offers
FROM students AS s
LEFT JOIN applications AS a ON a.student_id = s.student_id
GROUP BY s.student_id, s.full_name, s.department;

CREATE VIEW v_job_applicant_summary AS
SELECT
    j.job_id,
    c.company_name,
    j.job_title,
    j.package_lpa,
    COUNT(DISTINCT a.student_id) AS applicant_count,
    COUNT(DISTINCT CASE
        WHEN a.application_status = 'accepted' THEN a.student_id
    END) AS accepted_count
FROM jobs AS j
JOIN companies AS c ON c.company_id = j.company_id
LEFT JOIN applications AS a ON a.job_id = j.job_id
GROUP BY j.job_id, c.company_name, j.job_title, j.package_lpa;
