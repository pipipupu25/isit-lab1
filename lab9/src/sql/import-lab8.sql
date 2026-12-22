-- Прежняя схема lab8 остаётся источником, приложение работает в public.
-- Свой идентификатор импорта защищает от дублирования при повторном запуске.
ALTER TABLE public.repairs ADD COLUMN IF NOT EXISTS legacy_id integer UNIQUE;
INSERT INTO public.clients(name,phone)
SELECT name,phone FROM lab8.clients ON CONFLICT (phone) DO NOTHING;
INSERT INTO public.executors(name,specialization,phone)
SELECT name,specialization,phone FROM lab8.executors old
WHERE NOT EXISTS (
   SELECT 1 FROM public.executors current
   WHERE current.name=old.name AND current.specialization=old.specialization
     AND current.phone IS NOT DISTINCT FROM old.phone
)
ON CONFLICT (phone) DO NOTHING;

WITH target AS (
 SELECT id FROM public.service_areas WHERE title='Основной корпус' ORDER BY id LIMIT 1
), inserted AS (
 INSERT INTO public.service_areas(title,description)
 SELECT 'Основной корпус','Импорт из лабораторной №8'
 WHERE NOT EXISTS (SELECT 1 FROM target)
 RETURNING id
), area AS (
 SELECT id FROM target UNION ALL SELECT id FROM inserted
)
INSERT INTO public.repairs(service_area_id,client_id,executor_id,title,description,asset_location,status,priority,created_at,legacy_id)
SELECT area.id,c.id,e.id,r.title,coalesce(r.description,''),r.asset_location,r.status,r.priority,r.created_at,r.id
FROM lab8.repairs r
CROSS JOIN area
JOIN lab8.clients lc ON lc.id=r.client_id
JOIN public.clients c ON c.phone=lc.phone
LEFT JOIN lab8.executors le ON le.id=r.executor_id
LEFT JOIN LATERAL (
 SELECT id FROM public.executors pe
 WHERE (le.phone IS NOT NULL AND pe.phone=le.phone)
    OR (le.phone IS NULL AND pe.phone IS NULL AND pe.name=le.name AND pe.specialization=le.specialization)
 ORDER BY id LIMIT 1
) e ON true
ON CONFLICT (legacy_id) DO NOTHING;
