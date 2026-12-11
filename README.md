# Student Placement Management System

A small MySQL project that models the part of campus placements students and coordinators deal with every year: who is graduating, which companies are hiring, what skills each role needs, and how applications turn out.

It’s designed to be explored in SQL. There’s no app to install and no Java or Python code—just a database, sample records, and queries you can run and adapt.

## What’s in the project

| File | What it does |
| --- | --- |
| `schema.sql` | Creates the database and its tables, then adds keys, constraints, indexes, views, triggers, and a stored procedure. |
| `sample_data.sql` | Adds a small, connected set of students, companies, jobs, skills, and applications. |
| `queries.sql` | Provides placement reports and examples of joins, aggregates, filters, and subqueries. |
| `advanced_queries.sql` | Shows how to use the views and procedure, and demonstrates updates, deletes, transactions, and indexes. |

> **Heads-up:** Running `schema.sql` again drops and recreates the project tables. Use it to start fresh, not on a database whose data you want to keep.

## How the data fits together

- A company can post several jobs. Each job belongs to one company.
- Students apply to jobs through `applications`. A student can apply to many jobs, but can apply to a particular job only once.
- Students can list many skills, and each job can require many skills. The `student_skills` and `job_required_skills` tables connect those records.

```text
companies ──< jobs ──< applications >── students
                 |                         |
                 v                         v
        job_required_skills          student_skills
                 |                         |
                 └──────── skills ─────────┘
```

The database uses primary and foreign keys to keep these relationships consistent. Unique, check, and not-null constraints catch invalid or duplicate data.

For the reports in this project, a student is **placed** after accepting an offer (`accepted`). An offer is counted as received when its status is `offered` or `accepted`. Packages are shown in LPA (lakhs per annum).

## Get started

You’ll need MySQL **8.0.16 or later** and MySQL Workbench, or the MySQL command-line client. The minimum version matters because the schema uses enforced `CHECK` constraints.

### In MySQL Workbench

1. Connect to your MySQL server.
2. Open `schema.sql` and run the entire script. It creates and selects the `student_placement` database.
3. Open and run `sample_data.sql`.
4. Open and run `queries.sql` to explore the reports.
5. Open and run `advanced_queries.sql` for the extra examples.

Run the files in that order. The trigger test in `advanced_queries.sql` is commented out because it intentionally causes an error when it tries to apply to a closed job.

### From a terminal

In the directory containing the files, run each command in order. MySQL will prompt for your password:

```text
mysql -u your_user -p < schema.sql
mysql -u your_user -p < sample_data.sql
mysql -u your_user -p < queries.sql
mysql -u your_user -p < advanced_queries.sql
```

Use an account that can create databases. Keep passwords out of SQL files and source control.

## A few things to try

### Who qualifies for a job?

In `queries.sql`, change `@job_id` to another job ID. A student qualifies if their CGPA and graduation year meet the job requirements, they have every required skill, and they haven’t already applied. You can also call the stored procedure:

```sql
CALL GetEligibleStudents(1);
```

### How are placement rates calculated?

The department report counts each student once, even if they have multiple applications. With the included sample data, it returns:

| Department | Students | Placed | Placement rate |
| --- | ---: | ---: | ---: |
| Business Administration | 3 | 2 | 66.67% |
| Information Technology | 3 | 1 | 33.33% |
| Computer Science | 4 | 1 | 25.00% |

Overall, **4 of 10 students are placed (40.00%)**.

### What do accepted offers pay?

The accepted-package query returns **4 students**, with a total of **45.00 LPA**. The average is **11.25 LPA**, the highest is **13.50 LPA**, and the lowest is **8.50 LPA**.

These figures describe the sample records in `sample_data.sql`; changing the data will change the results.

## SQL you can practice

The scripts include:

- Creating tables and records, then updating and deleting data.
- Filtering and sorting with `WHERE` and `ORDER BY`.
- Summarizing with `GROUP BY`, `COUNT`, `SUM`, `AVG`, `MAX`, and `MIN`.
- `INNER JOIN`, `LEFT JOIN`, and `RIGHT JOIN`.
- Nested and correlated subqueries, including `NOT EXISTS`.
- Views and a stored procedure for reusable reports.
- Triggers that prevent new applications to closed jobs while allowing status updates on applications already in progress.
- Indexes, foreign keys, and data constraints.
- Transactions with both `COMMIT` and `ROLLBACK`.

The rollback example temporarily deletes an application, then restores it. The commit example updates a phone number to the value it already has, so it demonstrates committing without changing the sample data.
