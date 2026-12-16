-- 1. Технические факультеты, где обучается (суммарная вместимость) больше 200 студентов.
SELECT f.*, SUM(g.max_people) AS enrolled_students
FROM faculties AS f
JOIN groups AS g ON g.faculty_id = f.faculty_id
WHERE f.activity_type = 'Техническая'
GROUP BY f.faculty_id
HAVING SUM(g.max_people) > 200;

-- 2. Группы факультета теоретической физики вместимостью больше 20.
SELECT g.*
FROM groups AS g
JOIN faculties AS f ON f.faculty_id = g.faculty_id
WHERE f.faculty_name = 'Факультет теоретической физики'
  AND g.max_people > 20;

-- 3. Создаём таблицу по запросу № 1 и добавляем номера групп.
DROP TABLE IF EXISTS lab2_faculty_groups;

CREATE TABLE lab2_faculty_groups AS
SELECT f.faculty_id, f.faculty_name, f.foundation_date, f.activity_type,
       f.max_students AS faculty_max_students, s.enrolled_students,
       g.group_number, g.max_people AS group_max_students, g.curator
FROM faculties AS f
JOIN groups AS g ON g.faculty_id = f.faculty_id
JOIN (
    SELECT faculty_id, SUM(max_people) AS enrolled_students
    FROM groups
    GROUP BY faculty_id
) AS s ON s.faculty_id = f.faculty_id
WHERE f.activity_type = 'Техническая'
  AND s.enrolled_students > 200;

-- 4. Добавляем группы вместимостью меньше 15, без дублей.
INSERT INTO lab2_faculty_groups
    (faculty_id, faculty_name, foundation_date, activity_type, faculty_max_students,
     enrolled_students, group_number, group_max_students, curator)
SELECT f.faculty_id, f.faculty_name, f.foundation_date, f.activity_type, f.max_students,
       s.enrolled_students, g.group_number, g.max_people, g.curator
FROM groups AS g
JOIN faculties AS f ON f.faculty_id = g.faculty_id
JOIN (
    SELECT faculty_id, SUM(max_people) AS enrolled_students
    FROM groups
    GROUP BY faculty_id
) AS s ON s.faculty_id = f.faculty_id
WHERE g.max_people < 15
  AND NOT EXISTS (
      SELECT 1
      FROM lab2_faculty_groups AS t
      WHERE t.group_number = g.group_number
  );

-- 5. Меняем первую букву номера группы технического факультета на «Т».
UPDATE lab2_faculty_groups
SET group_number = 'Т' || SUBSTRING(group_number FROM 2)
WHERE activity_type = 'Техническая'
RETURNING group_number, faculty_name;

-- 6. Удаляем из созданной таблицы группы без куратора.
DELETE FROM lab2_faculty_groups
WHERE NULLIF(BTRIM(curator), '') IS NULL
RETURNING group_number, faculty_name;

-- 7. Считаем группы и суммарную вместимость групп каждого факультета.
SELECT f.faculty_name,
       COUNT(g.group_number) AS group_count,
       COALESCE(SUM(g.max_people), 0) AS max_possible_students
FROM faculties AS f
LEFT JOIN groups AS g ON g.faculty_id = f.faculty_id
GROUP BY f.faculty_id
ORDER BY f.faculty_id;
