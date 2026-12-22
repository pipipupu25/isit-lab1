\set ON_ERROR_STOP on
SET search_path TO lab8;
CREATE OR REPLACE VIEW executor_workload AS
SELECT e.id,e.name,count(r.id) FILTER (WHERE r.status='in_progress') AS open_repairs
FROM executors e LEFT JOIN repairs r ON r.executor_id=e.id
GROUP BY e.id,e.name;
SELECT * FROM executor_workload WHERE id<=4 ORDER BY id;
