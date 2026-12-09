# Практична робота №10. Цілісність даних, ключі та обмеження

Скрипт із таблицями, перевірками й закоментованими тестами порушень: [`constraints.sql`](./constraints.sql) (схема `integrity` у PostgreSQL).

---

## Обмеження — команда, що його порушує — повідомлення

| Обмеження | Команда, що порушує | Повідомлення PostgreSQL |
| :--- | :--- | :--- |
| `PRIMARY KEY` | `INSERT INTO integrity.departments (department_id, code, name) VALUES (1, 'BIO', 'Біологія');` | `ERROR: duplicate key value violates unique constraint "pk_int_departments"` |
| `FOREIGN KEY` | `INSERT INTO integrity.courses (department_id, code, title, credits) VALUES (999, 'ERR', 'Неіснуючий підрозділ', 3);` | `ERROR: insert or update on table "courses" violates foreign key constraint "fk_int_courses_department"` |
| `UNIQUE` | `INSERT INTO integrity.departments (code, name) VALUES ('IT', 'Дубль коду');` | `ERROR: duplicate key value violates unique constraint "uq_int_departments_code"` |
| `NOT NULL` | `INSERT INTO integrity.departments (code, name) VALUES ('CHEM', NULL);` | `ERROR: null value in column "name" of relation "departments" violates not-null constraint` |
| `CHECK` | `INSERT INTO integrity.courses (department_id, code, title, credits) VALUES (1, 'BIG', 'Забагато кредитів', 45);` | `ERROR: new row for relation "courses" violates check constraint "chk_int_courses_credits"` |
| `DEFAULT` + `NOT NULL` | `INSERT INTO integrity.courses (department_id, code, title, credits) VALUES (1, 'NUL', 'Явний NULL', NULL);` | `ERROR: null value in column "credits" of relation "courses" violates not-null constraint` |

---

## `ON DELETE RESTRICT` і `ON DELETE CASCADE`

### `RESTRICT` (`departments` ← `courses`)
У підрозділі `1` (`IT`) є курс `10` (`DB`). Коли виконуємо:

```sql
DELETE FROM integrity.departments WHERE department_id = 1;
```

PostgreSQL зупиняє видалення:

```text
ERROR: update or delete on table "departments" violates foreign key constraint "fk_int_courses_department" on table "courses"
DETAIL: Key (department_id)=(1) is still referenced from table "courses".
```

Підрозділ `2` (`FIZ`), де курсів немає, видалився б без помилки.

### `CASCADE` (`courses` ← `course_modules`)
До `DELETE FROM integrity.courses WHERE course_id = 10;` у `integrity.course_modules` було **2 рядки**:

| `module_id` | `course_id` | `title` |
| :--- | :--- | :--- |
| 1 | 10 | `ER-моделювання` |
| 2 | 10 | `SQL DDL і DML` |

Після видалення курсу `10` у `integrity.course_modules` лишається **0 рядків** — модулі пішли разом із курсом без окремого `DELETE`.

---

## `UNIQUE` та `NULL`

У `integrity.departments` вставлено 2 рядки з `email = NULL` — обидва прийняті. Стандартний `UNIQUE` допускає скільки завгодно `NULL`, бо невідоме значення не дорівнює іншому невідомому. Коли треба пустити лише один `NULL`, у PostgreSQL 15+ пишуть `UNIQUE NULLS NOT DISTINCT (email)`.

---

## Коли спрацьовують `CHECK` і `DEFAULT`

* **`DEFAULT 3`** підставляється, коли стовпець **не вказали** в `INSERT` (або явно написали `DEFAULT`). Якщо передати `NULL`, `DEFAULT` не підмінить його — при `NOT NULL` буде помилка.
* **`CHECK (credits BETWEEN 1 AND 30)`** перевіряється на кожному `INSERT` і `UPDATE` уже після підстановки `DEFAULT`. Значення `3` проходить, `0` або `45` — ні.

---

## Відповіді на питання для захисту

1. **Як `CHECK` взаємодіє з `NULL`?**
   * `CHECK` падає тільки на `FALSE`. Якщо вираз дає `UNKNOWN` (через `NULL`), рядок проходить — тому для обов'язкових полів `CHECK` ставлять у парі з `NOT NULL`.

2. **Коли доцільний `CASCADE`, а коли `RESTRICT`?**
   * `CASCADE` — для залежних частин без власного життя (модулі курсу, позиції чернетки). `RESTRICT` — там, де випадкове видалення ламає облік (підрозділ із курсами, читач із книгами).

3. **Чому `UNIQUE` допускає кілька `NULL`?**
   * Бо `NULL` означає «значення невідоме», а не конкретну величину — два `NULL` не вважаються рівними між собою.

4. **Що захищає `FOREIGN KEY`?**
   * Посилальну цілісність: не дає записати посилання на неіснуючий батьківський рядок і не дає непомітно прибрати або змінити батьківський ключ, поки на нього посилаються.
