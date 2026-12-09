# Практична робота №8. Структура бази та об'єкти SQL DDL

Повна схема бібліотеки з ПР №4 винесена в [`schema.sql`](./schema.sql) (схема `library` у базі `college`). Досліди з `ALTER`, `TRUNCATE` і `DROP` лежать у [`alter.sql`](./alter.sql).

---

## Що показали досліди

* **`ALTER` на `library.test_courses`:** `ADD COLUMN` додає стовпець, `SET DEFAULT` діє на нові рядки (старі не переписує), `DROP COLUMN` ховає стовпець і прибирає доступ до його значень.
* **`TRUNCATE` проти `DROP` на `library.temp_notes`:** після `INSERT` було 2 рядки; `TRUNCATE ... RESTART IDENTITY` обнулив лічильник і дав `0` рядків, але таблиця лишилася. `DROP TABLE` знищив сам об'єкт — далі звертатися вже ні до чого.

---

## Помилка при видаленні батьківської таблиці

Коли запускаємо `DROP TABLE library.books;`, PostgreSQL зупиняє команду:

```text
ERROR:  cannot drop table library.books because other objects depend on it
DETAIL:  constraint fk_book_authors_book on table library.book_authors depends on table library.books
constraint fk_copies_book on table library.copies depends on table library.books
HINT:  Use DROP ... CASCADE to drop the dependent objects too.
```

База не дає залишити в `book_authors` і `copies` посилання в порожнечу. `DROP TABLE library.books CASCADE;` не видалить рядки з `copies`, а **відірве самі обмеження `FOREIGN KEY`** — тихо зламавши посилальну цілісність. Правильний шлях — видаляти в зворотному порядку залежностей, як на початку [`schema.sql`](./schema.sql).

---

## Небезпечні зміни структури

| Зміна | Чим небезпечна |
| :--- | :--- |
| `DROP COLUMN` | Дані стовпця втрачаються для запитів одразу; відкотити без бекапу не вийде |
| Звуження типу (`TEXT` → `VARCHAR(10)`, `NUMERIC(10, 2)` → `INTEGER`) | Або впаде на довгих/дробових значеннях, або округлить копійки |
| `SET NOT NULL` на заповненій таблиці | Впаде, якщо є `NULL`, і бере суворе блокування на перевірку рядків |
| `ADD CONSTRAINT` (`CHECK`, `UNIQUE`, `FK`) | Блокує запис під час перевірки; на великій таблиці це простий сервісу |
| `DROP TABLE ... CASCADE` | Зносить залежні `FK`, подання й індекси разом із потрібним |
| `ALTER TABLE` у PostgreSQL із переписуванням таблиці | Бере `ACCESS EXCLUSIVE` — читання й запис стоять у черзі |

---

## Відповіді на питання для захисту

1. **Чим `TRUNCATE` відрізняється від `DELETE`?**
   * `TRUNCATE` миттєво скидає сторінки всієї таблиці без фільтра `WHERE`, не ганяє построкові тригери `ON DELETE` і бере сильне блокування. `DELETE` іде по рядках, підтримує `WHERE`, але лишає «мертві» версії рядків до `VACUUM`.

2. **Як безпечно змінити структуру таблиці з даними?**
   * Робити в кілька кроків: додати новий стовпець без `NOT NULL`, перелити дані батчами, додати обмеження через `NOT VALID` + `VALIDATE CONSTRAINT`, перемкнути код і лише потім прибирати старе. Перед цим — бекап і прогін на копії.

3. **Чому PostgreSQL забороняє `DROP` таблиці, на яку є посилання?**
   * Бо на неї зав'язані `FOREIGN KEY` інших таблиць. Без заборони залишилися б «висячі» ключі, і посилальна цілісність перестала б працювати.

4. **Коли `ALTER` може призвести до втрати даних?**
   * При `DROP COLUMN`, при зміні типу з округленням або обрізанням через `USING`, а також при `DROP TABLE ... CASCADE`, коли разом із об'єктом зникають залежні подання й обмеження.
