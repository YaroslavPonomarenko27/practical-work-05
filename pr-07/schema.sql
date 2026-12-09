CREATE SCHEMA IF NOT EXISTS college;

DROP TABLE IF EXISTS college.enrollments;
DROP TABLE IF EXISTS college.courses;
DROP TABLE IF EXISTS college.students;
DROP TABLE IF EXISTS college.departments;

CREATE TABLE college.departments (
    department_id INTEGER GENERATED ALWAYS AS IDENTITY,
    code VARCHAR(10) NOT NULL,
    name TEXT NOT NULL,
    CONSTRAINT pk_departments PRIMARY KEY (department_id),
    CONSTRAINT uq_departments_code UNIQUE (code)
);

CREATE TABLE college.courses (
    course_id INTEGER GENERATED ALWAYS AS IDENTITY,
    department_id INTEGER NOT NULL,
    code VARCHAR(16) NOT NULL,
    title TEXT NOT NULL,
    credits SMALLINT NOT NULL,
    tuition NUMERIC(10, 2) NOT NULL,
    CONSTRAINT pk_courses PRIMARY KEY (course_id),
    CONSTRAINT uq_courses_code UNIQUE (code),
    CONSTRAINT fk_courses_department FOREIGN KEY (department_id)
        REFERENCES college.departments (department_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT chk_courses_credits CHECK (credits BETWEEN 1 AND 30),
    CONSTRAINT chk_courses_tuition CHECK (tuition >= 0)
);

CREATE TABLE college.students (
    student_id INTEGER GENERATED ALWAYS AS IDENTITY,
    full_name TEXT NOT NULL,
    group_code VARCHAR(16) NOT NULL,
    CONSTRAINT pk_students PRIMARY KEY (student_id)
);

CREATE TABLE college.enrollments (
    student_id INTEGER NOT NULL,
    course_id INTEGER NOT NULL,
    enrolled_on DATE NOT NULL DEFAULT CURRENT_DATE,
    grade SMALLINT,
    CONSTRAINT pk_enrollments PRIMARY KEY (student_id, course_id),
    CONSTRAINT fk_enrollments_student FOREIGN KEY (student_id)
        REFERENCES college.students (student_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_enrollments_course FOREIGN KEY (course_id)
        REFERENCES college.courses (course_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT chk_enrollments_grade CHECK (grade IS NULL OR grade BETWEEN 0 AND 100)
);

SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'college'
ORDER BY table_name;
