\set ON_ERROR_STOP on
SET search_path TO lab8;
BEGIN;
INSERT INTO clients(name,phone)
SELECT 'Учебный клиент '||n, '+7 000 900-'||lpad(n::text,5,'0')
FROM generate_series(5,400) AS n ORDER BY n;
INSERT INTO executors(name,specialization)
SELECT 'Учебный исполнитель '||n,'ремонт' FROM generate_series(5,200) AS n ORDER BY n;
INSERT INTO repairs(client_id,executor_id,title,status,priority,created_at)
SELECT 1+n%400, CASE WHEN n%17=0 THEN NULL ELSE 1+n%200 END,
       'Учебная заявка '||n, CASE WHEN n%11=0 THEN 'in_progress' ELSE 'done' END,
       CASE WHEN n%19=0 THEN 'high' ELSE 'medium' END, DATE '2025-01-01'+(n%365)
FROM generate_series(1,150000) AS n;
COMMIT;
ANALYZE repairs;
SELECT count(*) AS repair_count FROM repairs;
