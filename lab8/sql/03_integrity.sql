\set ON_ERROR_STOP on
SET search_path TO lab8;
BEGIN;
DO $test$
DECLARE
    message text;
    state text;
    item record;
BEGIN
    FOR item IN SELECT * FROM (VALUES
        ('Внешний ключ клиента', '23503', $sql$INSERT INTO repairs(client_id,title) VALUES (999999,'Нет клиента')$sql$),
        ('Недопустимый статус', '23514', $sql$UPDATE repairs SET status='unknown' WHERE id=1$sql$),
        ('Короткое название', '23514', $sql$UPDATE repairs SET title='x' WHERE id=1$sql$),
        ('Обязательное название', '23502', $sql$UPDATE repairs SET title=NULL WHERE id=1$sql$),
        ('Повтор телефона', '23505', $sql$UPDATE clients SET phone=(SELECT phone FROM clients WHERE id=1) WHERE id=2$sql$),
        ('Повтор профиля 1:1', '23505', $sql$INSERT INTO executor_profiles(executor_id) VALUES (1)$sql$),
        ('Повтор связи N:M', '23505', $sql$INSERT INTO repair_categories VALUES (1,1)$sql$),
        ('Удаление клиента с заявкой (RESTRICT)', '23503', $sql$DELETE FROM clients WHERE id=1$sql$),
        ('Удаление связанной категории (RESTRICT)', '23503', $sql$DELETE FROM categories WHERE id=1$sql$)
    ) AS cases(label, expected, command)
    LOOP
        BEGIN
            EXECUTE item.command;
            RAISE EXCEPTION 'Проверка %: ожидалась ошибка', item.label;
        EXCEPTION WHEN OTHERS THEN
            GET STACKED DIAGNOSTICS state = RETURNED_SQLSTATE, message = MESSAGE_TEXT;
            IF state <> item.expected THEN RAISE; END IF;
            RAISE NOTICE '% [%]: %', item.label, state, message;
        END;
    END LOOP;

    DELETE FROM executors WHERE id=1;
    IF EXISTS (SELECT 1 FROM executor_profiles WHERE executor_id=1)
       OR NOT EXISTS (SELECT 1 FROM repairs WHERE id=1 AND executor_id IS NULL)
       OR (SELECT count(*) FROM repair_comments WHERE repair_id=1 AND executor_id IS NULL) <> 2
    THEN RAISE EXCEPTION 'Неверное удаление исполнителя'; END IF;
    RAISE NOTICE 'CASCADE удалил профиль, SET NULL сохранил заявку и её комментарии';

    DELETE FROM repairs WHERE id=1;
    IF EXISTS (SELECT 1 FROM repair_comments WHERE repair_id=1)
       OR EXISTS (SELECT 1 FROM repair_categories WHERE repair_id=1)
    THEN RAISE EXCEPTION 'Неверное каскадное удаление заявки'; END IF;
    RAISE NOTICE 'CASCADE удалил комментарии и связи с категориями';
END;
$test$;
ROLLBACK;

SELECT id, executor_id FROM repairs WHERE id=1;
