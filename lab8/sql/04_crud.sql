\set ON_ERROR_STOP on
SET search_path TO lab8;
BEGIN;
-- POST /api/repairs
INSERT INTO repairs(client_id,title,asset_location)
VALUES (1,'Не работает дверной доводчик','106')
RETURNING id AS demo_id \gset
SELECT :demo_id AS created_repair;
INSERT INTO repair_categories (repair_id,category_id) VALUES (:demo_id,3);

-- GET /api/repairs?status=in_progress&client_id=1
SELECT id,title,status,priority FROM repairs
WHERE status='in_progress' AND client_id=1 ORDER BY created_at DESC,id DESC;

-- GET /api/repairs/{id}
SELECT id,title,description,asset_location FROM repairs WHERE id=:demo_id;

-- JOIN с клиентом и LEFT JOIN с необязательным исполнителем.
SELECT r.id,r.title,c.name AS client,e.name AS executor
FROM repairs AS r JOIN clients AS c ON c.id=r.client_id
LEFT JOIN executors AS e ON e.id=r.executor_id ORDER BY r.id;

-- Поиск по связи N:M.
SELECT r.id,r.title,c.name AS category
FROM repair_categories AS rc JOIN repairs AS r ON r.id=rc.repair_id
JOIN categories AS c ON c.id=rc.category_id
WHERE c.name='Мебель' ORDER BY r.id;

SELECT status,count(*) AS repairs FROM repairs GROUP BY status ORDER BY status;

-- PATCH /api/repairs/{id}
UPDATE repairs SET executor_id=3,status='done' WHERE id=:demo_id RETURNING id,status;
-- DELETE /api/repairs/{id}
DELETE FROM repairs WHERE id=:demo_id RETURNING id;
SELECT count(*) AS rows_after_delete FROM repairs WHERE id=:demo_id;
ROLLBACK;
