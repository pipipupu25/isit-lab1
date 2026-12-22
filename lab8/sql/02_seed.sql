\set ON_ERROR_STOP on
SET search_path TO lab8;
BEGIN;
-- Все ФИО и телефоны в примере условные.
INSERT INTO clients (name, phone) VALUES
 ('Анна Иванова','+7 000 100-00-01'),('Борис Петров','+7 000 100-00-02'),
 ('Вера Смирнова','+7 000 100-00-03'),('Илья Орлов','+7 000 100-00-04');
INSERT INTO executors (name, specialization, phone) VALUES
 ('Николай Волков','сантехника','+7 000 200-00-01'),
 ('Елена Соколова','электрика','+7 000 200-00-02'),
 ('Михаил Кузнецов','мебель',NULL),('Ольга Фомина','вентиляция',NULL);
INSERT INTO executor_profiles (executor_id,notes) VALUES
 (1,'Утренние смены'),(2,'Дежурный электрик'),(3,NULL);
INSERT INTO repairs (client_id,executor_id,title,description,asset_location,status,priority,created_at) VALUES
 (1,1,'Протекает кран в каб. 104','Проверить уплотнение','104','in_progress','high','2026-10-15'),
 (2,2,'Замена лампы в аудитории 205','Лампа заменена','205','done','medium','2026-10-14'),
 (1,NULL,'Расшатался стул',NULL,'104','in_progress','low','2026-10-16'),
 (3,4,'Гудит вытяжка','Шум при запуске','301','in_progress','medium','2026-10-16'),
 (4,3,'Не закрывается шкаф',NULL,NULL,'done','low','2026-10-17');
INSERT INTO categories(name) VALUES ('Сантехника'),('Электрика'),('Мебель'),('Вентиляция');
INSERT INTO repair_categories VALUES (1,1),(1,3),(2,2),(4,4),(5,3);
INSERT INTO repair_comments(repair_id,executor_id,body) VALUES
 (1,1,'Проведён осмотр'),(1,1,'Заказано уплотнение'),
 (2,2,'Освещение проверено'),(4,NULL,'Передано диспетчеру');
COMMIT;
SELECT 'repairs' AS relation, count(*) FROM repairs;
