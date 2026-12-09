ALTER TABLE college.enrollments
    ADD COLUMN IF NOT EXISTS status VARCHAR(20) NOT NULL DEFAULT 'active';

TRUNCATE TABLE
    college.enrollments,
    college.courses,
    college.students,
    college.departments
RESTART IDENTITY;

-- 1. Підрозділи та курси
INSERT INTO college.departments (code, name) VALUES
    ('IT', 'Інформаційні технології'),
    ('FIZ', 'Фізика');

INSERT INTO college.courses (department_id, code, title, credits, tuition) VALUES
    (1, 'DB', 'Бази даних', 4, 4800.00),
    (1, 'WEB', 'Вебтехнології', 3, 3600.00),
    (2, 'PHYS', 'Загальна фізика', 5, 5200.00);

-- 2. Студенти (RETURNING показує згенеровані id) та реєстрації
INSERT INTO college.students (full_name, group_code) VALUES
    ('Коваленко Андрій', '121'),
    ('Бондар Ірина', '121'),
    ('Мельник Тарас', '122'),
    ('Савченко Олена', '122')
RETURNING student_id, full_name, group_code;

INSERT INTO college.enrollments (student_id, course_id, enrolled_on, grade, status) VALUES
    (1, 1, DATE '2026-09-02', 92, 'active'),
    (1, 2, DATE '2026-09-02', 78, 'active'),
    (2, 1, DATE '2026-09-03', 85, 'active'),
    (3, 3, DATE '2026-09-04', NULL, 'active');

-- 3. Стан ДО UPDATE
SELECT student_id, course_id, status, grade
FROM college.enrollments
ORDER BY student_id, course_id;

UPDATE college.enrollments
SET status = 'completed'
WHERE course_id = 1 AND student_id = 1;

-- Стан ПІСЛЯ UPDATE
SELECT student_id, course_id, status, grade
FROM college.enrollments
ORDER BY student_id, course_id;

-- 4. Видалення одного запису за умовою WHERE
DELETE FROM college.enrollments
WHERE student_id = 3 AND course_id = 3;

SELECT student_id, course_id, status, grade
FROM college.enrollments
ORDER BY student_id, course_id;

-- 5. П'ять базових SELECT: псевдоніми, обчислювані стовпці, сортування
SELECT
    code AS course_code,
    title AS course_title,
    tuition AS semester_tuition,
    ROUND(tuition / credits, 2) AS cost_per_credit
FROM college.courses
ORDER BY cost_per_credit DESC;

SELECT
    code AS course_code,
    title AS course_title,
    credits,
    credits * 30 AS total_hours
FROM college.courses
ORDER BY total_hours DESC, code ASC;

SELECT
    student_id,
    full_name AS student_name,
    group_code AS grp
FROM college.students
ORDER BY group_code ASC, full_name ASC;

SELECT
    student_id,
    course_id,
    grade,
    100 - grade AS points_to_max
FROM college.enrollments
WHERE grade IS NOT NULL
ORDER BY grade DESC;

SELECT
    student_id,
    course_id,
    enrolled_on,
    enrolled_on + 14 AS drop_deadline
FROM college.enrollments
ORDER BY enrolled_on ASC, student_id ASC;
