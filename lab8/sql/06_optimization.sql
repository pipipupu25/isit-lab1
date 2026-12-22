\set ON_ERROR_STOP on
SET search_path TO lab8;
DROP INDEX IF EXISTS idx_repairs_client_date, idx_repairs_executor_status_date, idx_repairs_priority_date;
\echo Q1_BEFORE
EXPLAIN (ANALYZE, BUFFERS) SELECT id,title,status,created_at FROM repairs WHERE client_id=27 ORDER BY created_at DESC,id DESC LIMIT 20;
CREATE INDEX idx_repairs_client_date ON repairs (client_id,created_at DESC,id DESC);
\echo Q1_AFTER
EXPLAIN (ANALYZE, BUFFERS) SELECT id,title,status,created_at FROM repairs WHERE client_id=27 ORDER BY created_at DESC,id DESC LIMIT 20;

\echo Q2_BEFORE
EXPLAIN (ANALYZE, BUFFERS) SELECT id,title,created_at FROM repairs WHERE executor_id=29 AND status='in_progress' ORDER BY created_at DESC,id DESC LIMIT 20;
CREATE INDEX idx_repairs_executor_status_date ON repairs (executor_id,status,created_at DESC,id DESC);
\echo Q2_AFTER
EXPLAIN (ANALYZE, BUFFERS) SELECT id,title,created_at FROM repairs WHERE executor_id=29 AND status='in_progress' ORDER BY created_at DESC,id DESC LIMIT 20;

\echo Q3_BEFORE
EXPLAIN (ANALYZE, BUFFERS) SELECT id,title,created_at FROM repairs WHERE priority='high' AND created_at>=DATE '2025-12-01' ORDER BY created_at DESC,id DESC LIMIT 20;
CREATE INDEX idx_repairs_priority_date ON repairs (priority,created_at DESC,id DESC);
\echo Q3_AFTER
EXPLAIN (ANALYZE, BUFFERS) SELECT id,title,created_at FROM repairs WHERE priority='high' AND created_at>=DATE '2025-12-01' ORDER BY created_at DESC,id DESC LIMIT 20;

\echo WIDE_SELECTION
EXPLAIN (ANALYZE, BUFFERS) SELECT count(*) FROM repairs WHERE status='done';
\echo SUBSTRING
EXPLAIN (ANALYZE, BUFFERS) SELECT id FROM repairs WHERE title ILIKE '%12500%';
