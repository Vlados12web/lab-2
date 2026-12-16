-- 1. Выбрать технические факультеты, на которых обучается более 200 студентов.
SELECT f.*
FROM faculties AS f
JOIN groups AS g ON g.faculty_id = f.faculty_id
WHERE f.activity_type = 'Техническая'
GROUP BY f.faculty_id
HAVING SUM(g.max_people) > 200;

-- 2. Выбрать группы, обучающиеся на факультете теоретической физики, максимальное 
количество человек в которых больше 20. 
SELECT g.*
FROM groups AS g
JOIN faculties AS f ON f.faculty_id = g.faculty_id
WHERE f.faculty_name = 'Факультет теоретической физики'
  AND g.max_people > 20;

-- 3. Создать таблицу, содержащую данные 1 запроса и номера групп, относящихся к этим 
факультетам. 
DROP TABLE IF EXISTS lab2_faculty_groups;

SELECT f.*, g.group_number
INTO lab2_faculty_groups
FROM faculties AS f
JOIN groups AS g ON g.faculty_id = f.faculty_id
WHERE f.activity_type = 'Техническая'
  AND f.faculty_id IN (
      SELECT faculty_id
      FROM groups
      GROUP BY faculty_id
      HAVING SUM(max_people) > 200
  );

-- 4. В созданную таблицу добавить группы, в которых должно обучаться меньше 15 
человек. 
INSERT INTO lab2_faculty_groups
    (faculty_id, faculty_name, foundation_date, activity_type, max_students, group_number)
SELECT f.faculty_id, f.faculty_name, f.foundation_date, f.activity_type, f.max_students, g.group_number
FROM groups AS g
JOIN faculties AS f ON f.faculty_id = g.faculty_id
WHERE g.max_people < 15
  AND NOT EXISTS (
      SELECT 1
      FROM lab2_faculty_groups AS t
      WHERE t.group_number = g.group_number
  );

-- 5. В созданной таблице у всех групп, относящихся к техническим факультетам изменить 
первую букву на «Т»
UPDATE lab2_faculty_groups
SET group_number = 'Т' || SUBSTRING(group_number FROM 2)
WHERE activity_type = 'Техническая'
RETURNING group_number, faculty_name;

-- 6.Удалить из созданной таблицы все записи для групп, у которых отсутствует куратор. 
DELETE FROM lab2_faculty_groups
WHERE group_number IN (
    SELECT group_number
    FROM groups
    WHERE NULLIF(BTRIM(curator), '') IS NULL
)
RETURNING group_number, faculty_name;

-- 7.Посчитать количество групп и максимально возможное количество студентов на 
каждом факультете. 
SELECT f.faculty_name,
       COUNT(g.group_number) AS group_count,
       COALESCE(SUM(g.max_people), 0) AS max_possible_students
FROM faculties AS f
LEFT JOIN groups AS g ON g.faculty_id = f.faculty_id
GROUP BY f.faculty_id
ORDER BY f.faculty_id;
