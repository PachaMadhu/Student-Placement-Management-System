USE student_placement;

INSERT INTO students
    (student_id, full_name, email, phone, department, graduation_year, cgpa)
VALUES
    (1, 'Aarav Mehta', 'aarav.mehta@example.com', '9876500001', 'Computer Science', 2026, 8.70),
    (2, 'Diya Sharma', 'diya.sharma@example.com', '9876500002', 'Computer Science', 2026, 8.20),
    (3, 'Kabir Rao', 'kabir.rao@example.com', '9876500003', 'Computer Science', 2027, 7.60),
    (4, 'Meera Nair', 'meera.nair@example.com', '9876500004', 'Computer Science', 2026, 9.10),
    (5, 'Ishaan Kapoor', 'ishaan.kapoor@example.com', '9876500005', 'Information Technology', 2026, 8.40),
    (6, 'Ananya Iyer', 'ananya.iyer@example.com', '9876500006', 'Information Technology', 2027, 8.00),
    (7, 'Rohan Das', 'rohan.das@example.com', '9876500007', 'Information Technology', 2026, 7.30),
    (8, 'Sara Khan', 'sara.khan@example.com', '9876500008', 'Business Administration', 2026, 8.60),
    (9, 'Vivaan Patel', 'vivaan.patel@example.com', '9876500009', 'Business Administration', 2027, 7.80),
    (10, 'Nisha Verma', 'nisha.verma@example.com', '9876500010', 'Business Administration', 2026, 8.10);

INSERT INTO companies
    (company_id, company_name, industry, website)
VALUES
    (1, 'TechNova Solutions', 'Information Technology', 'https://technova.example.com'),
    (2, 'DataWorks Analytics', 'Data and Analytics', 'https://dataworks.example.com'),
    (3, 'Skyline Cloud', 'Cloud Computing', 'https://skyline.example.com'),
    (4, 'GreenLeaf Foods', 'Food and Consumer Goods', 'https://greenleaf.example.com'),
    (5, 'BrightPath Consulting', 'Management Consulting', 'https://brightpath.example.com');

INSERT INTO skills (skill_id, skill_name)
VALUES
    (1, 'SQL'),
    (2, 'Python'),
    (3, 'Java'),
    (4, 'Git'),
    (5, 'Excel'),
    (6, 'AWS'),
    (7, 'Linux'),
    (8, 'Communication');

INSERT INTO jobs
    (job_id, company_id, job_title, location, package_lpa, min_cgpa,
     min_graduation_year, max_graduation_year, job_status, posted_at)
VALUES
    (1, 1, 'Junior Software Engineer', 'Bengaluru', 12.50, 7.00, 2026, 2027, 'open', '2026-01-10'),
    (2, 1, 'Graduate Data Analyst', 'Hyderabad', 10.00, 7.50, 2026, 2026, 'open', '2026-01-15'),
    (3, 2, 'Associate Data Analyst', 'Pune', 10.50, 7.00, 2026, 2027, 'open', '2026-01-18'),
    (4, 4, 'Business Operations Associate', 'Mumbai', 8.50, 7.00, 2026, 2026, 'open', '2026-01-20'),
    (5, 3, 'Cloud Support Engineer', 'Chennai', 13.50, 7.50, 2026, 2027, 'open', '2026-01-22'),
    (6, 5, 'Junior Business Analyst', 'Gurugram', 9.00, 7.00, 2026, 2027, 'closed', '2025-11-01');

INSERT INTO student_skills (student_id, skill_id, proficiency)
VALUES
    (1, 1, 'advanced'), (1, 2, 'intermediate'), (1, 4, 'intermediate'),
    (2, 1, 'intermediate'), (2, 2, 'intermediate'), (2, 5, 'advanced'),
    (3, 1, 'intermediate'), (3, 3, 'advanced'), (3, 4, 'intermediate'),
    (4, 1, 'advanced'), (4, 2, 'advanced'), (4, 4, 'advanced'),
    (5, 1, 'intermediate'), (5, 2, 'advanced'), (5, 5, 'intermediate'),
    (6, 1, 'intermediate'), (6, 5, 'advanced'), (6, 8, 'advanced'),
    (7, 2, 'intermediate'), (7, 6, 'intermediate'), (7, 7, 'intermediate'),
    (8, 1, 'intermediate'), (8, 5, 'advanced'), (8, 8, 'advanced'),
    (9, 3, 'intermediate'), (9, 4, 'intermediate'), (9, 6, 'advanced'), (9, 7, 'intermediate'),
    (10, 1, 'intermediate'), (10, 5, 'intermediate'), (10, 8, 'advanced');

INSERT INTO job_required_skills (job_id, skill_id)
VALUES
    (1, 1), (1, 2),
    (2, 1), (2, 5),
    (3, 1), (3, 5),
    (4, 5), (4, 8),
    (5, 6), (5, 7),
    (6, 1), (6, 5);

INSERT INTO applications
    (application_id, student_id, job_id, application_status, applied_at)
VALUES
    (1, 1, 1, 'accepted', '2026-02-01'),
    (2, 2, 1, 'shortlisted', '2026-02-02'),
    (3, 3, 1, 'applied', '2026-02-03'),
    (4, 2, 2, 'offered', '2026-02-05'),
    (5, 5, 3, 'accepted', '2026-02-06'),
    (6, 6, 3, 'offered', '2026-02-07'),
    (7, 7, 3, 'rejected', '2026-02-08'),
    (8, 8, 4, 'accepted', '2026-02-09'),
    (9, 9, 4, 'rejected', '2026-02-10'),
    (10, 10, 5, 'accepted', '2026-02-11'),
    (11, 3, 5, 'rejected', '2026-02-12');
