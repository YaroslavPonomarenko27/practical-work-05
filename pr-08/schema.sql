CREATE SCHEMA IF NOT EXISTS library;

DROP TABLE IF EXISTS library.loans;
DROP TABLE IF EXISTS library.copies;
DROP TABLE IF EXISTS library.book_authors;
DROP TABLE IF EXISTS library.readers;
DROP TABLE IF EXISTS library.books;
DROP TABLE IF EXISTS library.authors;

CREATE TABLE library.authors (
    author_id INTEGER GENERATED ALWAYS AS IDENTITY,
    full_name VARCHAR(150) NOT NULL,
    birth_year INTEGER,
    country VARCHAR(60),
    CONSTRAINT pk_authors PRIMARY KEY (author_id),
    CONSTRAINT chk_authors_birth_year CHECK (birth_year IS NULL OR birth_year BETWEEN 1000 AND 2026)
);

CREATE TABLE library.books (
    isbn VARCHAR(17) NOT NULL,
    title VARCHAR(255) NOT NULL,
    pub_year INTEGER,
    publisher VARCHAR(100),
    genre VARCHAR(50) NOT NULL DEFAULT 'Не вказано',
    CONSTRAINT pk_books PRIMARY KEY (isbn),
    CONSTRAINT chk_books_pub_year CHECK (pub_year IS NULL OR pub_year BETWEEN 1450 AND 2026)
);

CREATE TABLE library.book_authors (
    author_id INTEGER NOT NULL,
    isbn VARCHAR(17) NOT NULL,
    CONSTRAINT pk_book_authors PRIMARY KEY (author_id, isbn),
    CONSTRAINT fk_book_authors_author FOREIGN KEY (author_id)
        REFERENCES library.authors (author_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_book_authors_book FOREIGN KEY (isbn)
        REFERENCES library.books (isbn)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE library.copies (
    inventory_id INTEGER GENERATED ALWAYS AS IDENTITY,
    isbn VARCHAR(17) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'у наявності',
    shelf_number VARCHAR(20),
    CONSTRAINT pk_copies PRIMARY KEY (inventory_id),
    CONSTRAINT fk_copies_book FOREIGN KEY (isbn)
        REFERENCES library.books (isbn)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT chk_copies_status CHECK (status IN ('у наявності', 'видано', 'списано'))
);

CREATE TABLE library.readers (
    reader_id INTEGER GENERATED ALWAYS AS IDENTITY,
    full_name VARCHAR(150) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(100),
    reg_date DATE NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT pk_readers PRIMARY KEY (reader_id),
    CONSTRAINT uq_readers_phone UNIQUE (phone),
    CONSTRAINT uq_readers_email UNIQUE (email)
);

CREATE TABLE library.loans (
    loan_id INTEGER GENERATED ALWAYS AS IDENTITY,
    inventory_id INTEGER NOT NULL,
    reader_id INTEGER NOT NULL,
    issue_date DATE NOT NULL DEFAULT CURRENT_DATE,
    due_date DATE NOT NULL,
    return_date DATE,
    CONSTRAINT pk_loans PRIMARY KEY (loan_id),
    CONSTRAINT fk_loans_copy FOREIGN KEY (inventory_id)
        REFERENCES library.copies (inventory_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_loans_reader FOREIGN KEY (reader_id)
        REFERENCES library.readers (reader_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT chk_loans_due_date CHECK (due_date >= issue_date),
    CONSTRAINT chk_loans_return_date CHECK (return_date IS NULL OR return_date >= issue_date)
);
