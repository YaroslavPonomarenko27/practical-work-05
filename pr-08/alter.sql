DROP TABLE IF EXISTS library.test_courses;

CREATE TABLE library.test_courses (
    course_id INTEGER GENERATED ALWAYS AS IDENTITY,
    title TEXT NOT NULL,
    CONSTRAINT pk_test_courses PRIMARY KEY (course_id)
);

ALTER TABLE library.test_courses ADD COLUMN description TEXT;
ALTER TABLE library.test_courses ALTER COLUMN description SET DEFAULT 'опис відсутній';
ALTER TABLE library.test_courses DROP COLUMN description;

DROP TABLE IF EXISTS library.temp_notes;

CREATE TABLE library.temp_notes (
    note_id INTEGER GENERATED ALWAYS AS IDENTITY,
    body TEXT NOT NULL,
    CONSTRAINT pk_temp_notes PRIMARY KEY (note_id)
);

INSERT INTO library.temp_notes (body) VALUES ('Перша нотатка'), ('Друга нотатка');
SELECT COUNT(*) AS rows_before FROM library.temp_notes;

TRUNCATE TABLE library.temp_notes RESTART IDENTITY;

SELECT COUNT(*) AS rows_after_truncate FROM library.temp_notes;

DROP TABLE library.temp_notes;
DROP TABLE library.test_courses;

DROP TABLE library.books;
