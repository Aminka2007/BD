-- 1. Описание: Список студентов и названий курсов, на которые они записаны.
SELECT s.name, c.title
FROM school.student s
JOIN school.enrollment e ON s.student_id = e.student_id
JOIN school.course c ON e.course_id = c.course_id;

-- 2. Описание: Список курсов дороже 15 000 рублей с указанием их категории.
SELECT c.title, c.price, c.instructor_id
FROM school.course c
JOIN school.instructor i ON c.instructor_id = i.instructor_id
WHERE c.price > 15000 AND c.status = 'active';

-- 3. Описание: Студенты, которые сдали хотя бы одну работу (submission).
SELECT name, email
FROM school.student
WHERE student_id IN (
    SELECT student_id
    FROM school.submission
);

-- 4. Описание: Топ-3 самых дорогих курса.
SELECT title, price, price_rank
FROM (
    SELECT title, price,
           RANK() OVER (ORDER BY price DESC) AS price_rank
    FROM school.course
) AS ranked_courses
WHERE price_rank <= 3;

-- 5. Описание: Накопительная выручка по дням (нарастающий итог).
SELECT paid_at::date AS day, SUM(amount) AS daily_revenue,
       SUM(SUM(amount)) OVER (ORDER BY paid_at::date) AS running_total
FROM school.transaction
WHERE status = 'success'
GROUP BY paid_at::date;

-- 6. Описание: Категории, где средняя цена курса выше 10 000 рублей.
SELECT cat.name, AVG(c.price) AS avg_price
FROM school.category cat
JOIN school.course c ON cat.category_id = c.category_id
GROUP BY cat.category_id, cat.name
HAVING AVG(c.price) > 10000;

-- 7. Описание: Студенты и количество их оплат (выводит 0 вместо пустоты).
SELECT s.name, COALESCE(COUNT(t.transaction_id), 0) AS payments_count
FROM school.student s
LEFT JOIN school.transaction t ON s.student_id = t.student_id
GROUP BY s.student_id, s.name;

-- 8. Описание: Преподаватели, у которых есть хотя бы один активный курс.
SELECT i.full_name
FROM school.instructor i
WHERE EXISTS (
    SELECT 1 FROM school.course c
    WHERE c.instructor_id = i.instructor_id AND c.status = 'active'
);

-- 9. Описание: Временная таблица для расчета общей суммы покупок каждого студента.
WITH student_totals AS (
    SELECT student_id, SUM(amount) AS total_sum
    FROM school.transaction
    WHERE status = 'success'
    GROUP BY student_id
)
SELECT s.name, st.total_sum
FROM school.student s
JOIN student_totals st ON s.student_id = st.student_id;

-- 10. Описание: Разница в днях между текущей и предыдущей оплатой студента.
SELECT student_id, paid_at,
       paid_at - LAG(paid_at) OVER (PARTITION BY student_id ORDER BY paid_at) AS days_between_payments
FROM school.transaction
WHERE status = 'success';

-- 11. Описание: Детальный путь: Студент -> Сдача -> ДЗ -> Урок -> Курс.
SELECT s.name AS student, c.title AS course, l.title AS lesson, sub.submitted_at
FROM school.student s
JOIN school.submission sub ON s.student_id = sub.student_id
JOIN school.homework h ON sub.homework_id = h.homework_id
JOIN school.lesson l ON h.lesson_id = l.lesson_id
JOIN school.module m ON l.module_id = m.module_id
JOIN school.course c ON m.course_id = c.course_id;

-- 12. Описание: Количество уникальных студентов, совершивших покупки в каждом месяце.
SELECT DATE_TRUNC('month', paid_at) AS month, COUNT(DISTINCT student_id) AS unique_buyers
FROM school.transaction
WHERE status = 'success'
GROUP BY 1;

-- 13. Описание: Доля успешных транзакций от общего числа в процентах.
SELECT COUNT(*) AS total_trans,
       (SELECT COUNT(*) FROM school.transaction WHERE status = 'success')::float / COUNT(*) * 100 AS success_rate
FROM school.transaction;

-- 14. Описание: Сводная статистика выручки по категориям и курсам с промежуточными итогами.
SELECT cat.name AS category, c.title AS course, SUM(t.amount) AS revenue
FROM school.category cat
LEFT JOIN school.course c ON cat.category_id = c.category_id
LEFT JOIN school.transaction t ON c.course_id = t.course_id AND t.status = 'success'
GROUP BY ROLLUP(cat.name, c.title);

-- 15. Описание: Количество успешных и проваленных оплат для каждого студента.
SELECT s.name,
       COUNT(CASE WHEN t.status = 'success' THEN 1 END) AS success_payments,
       COUNT(CASE WHEN t.status = 'failed' THEN 1 END) AS failed_payments
FROM school.student s
JOIN school.transaction t ON s.student_id = t.student_id
GROUP BY s.student_id, s.name;