# Лабораторная работа № 8. Проектирование и реализация базы данных

**Предметная область:** система управления заявками на ремонт из [лабораторной № 1](../README.md) и [REST API лабораторной № 7](../lab7/docs/api.md).

Цель работы — перенести данные заявок из JSON в PostgreSQL, проверить целостность и CRUD и измерить эффект индексов на типичных запросах.

## Карточка предметной области

| Что определяем | Заявки на ремонт |
|---|---|
| Основная сущность | `repairs` — заявка с темой, датой, приоритетом и статусом |
| Связь 1:N | Заявитель `clients` может подать несколько заявок |
| Третья сущность | `executors` — исполнитель, которого можно назначить позднее |
| Связь N:M | Заявки и категории через `repair_categories` |
| Связь 1:1 | Исполнитель и его необязательный профиль `executor_profiles` |
| Дополнительная связь 1:N | У заявки может быть несколько технических комментариев |
| Основные ограничения | Тема от 3 символов, статусы `in_progress` и `done`, приоритеты `low`, `medium`, `high` |

## Схема

![ER-диаграмма заявок на ремонт](diagrams/images/er.png)

[Исходник PlantUML](diagrams/src/er.puml)

Все таблицы находятся в схеме `lab8`. Идентификаторы `id` имеют тип `integer`, генерируются автоматически и являются первичными ключами. Поля допускают NULL только там, где это указано ниже.

| Отношение | Поля и типы | Ограничения |
|---|---|---|
| `clients` | `id integer`, `name varchar(120)`, `phone varchar(32)` | Имя и телефон обязательны, телефон уникален |
| `executors` | `id integer`, `name varchar(120)`, `specialization varchar(80)`, `phone varchar(32)` | Телефон может быть NULL, указанный номер уникален |
| `executor_profiles` | `executor_id integer`, `notes text`, `active boolean` | `executor_id` одновременно PK и FK. Заметки могут отсутствовать, `active` по умолчанию true |
| `repairs` | `id integer`, `client_id integer`, `executor_id integer`, `title varchar(200)`, `description text`, `asset_location varchar(120)`, `status varchar(20)`, `priority varchar(10)`, `created_at date` | Исполнитель, описание и место могут отсутствовать. Тема, статус и приоритет проверяются через CHECK. По умолчанию `in_progress`, `medium` и текущая дата |
| `categories` | `id integer`, `name varchar(80)` | Название обязательно и уникально |
| `repair_categories` | `repair_id integer`, `category_id integer` | Оба поля — FK и входят в составной PK. Одна категория назначается заявке максимум один раз |
| `repair_comments` | `id integer`, `repair_id integer`, `executor_id integer`, `body text`, `created_at timestamp` | Автор может отсутствовать, текст обязательный и непустой, время по умолчанию текущее |

| Внешний ключ | При удалении родительской строки |
|---|---|
| `repairs.client_id → clients.id` | RESTRICT. Удаление заявителя с заявкой запрещено |
| `repairs.executor_id → executors.id` | SET NULL. Заявка остаётся, назначение снимается |
| `executor_profiles.executor_id → executors.id` | CASCADE. Профиль без исполнителя теряет смысл |
| `repair_categories.repair_id → repairs.id` | CASCADE. Удаляются назначения категорий |
| `repair_categories.category_id → categories.id` | RESTRICT. Связанную категорию нельзя удалить |
| `repair_comments.repair_id → repairs.id` | CASCADE. Удаляются комментарии заявки |
| `repair_comments.executor_id → executors.id` | SET NULL. Текст комментария сохраняется |

## Как воспроизвести

Требуется PostgreSQL 16 или выше. Из папки `lab8` выполните команды в PowerShell. Укажите собственный пароль через переменную среды `LAB8_DB_PASSWORD`, затем запустите контейнер.

```powershell
docker compose up -d
docker compose exec db pg_isready -U postgres -d repairdb
1..7 | ForEach-Object {
    $file = Get-ChildItem sql -Filter ('{0:00}_*.sql' -f $_)
    docker compose exec -T db psql -X -U postgres -d repairdb -f ('/sql/' + $file.Name)
    if ($LASTEXITCODE -ne 0) { throw "Ошибка в $($file.Name)" }
}
```

Без Docker создайте отдельную учебную базу `repairdb` и выполните те же файлы через `psql -X -U postgres -d repairdb -f sql/01_schema.sql` и далее по порядку. Повторный запуск с начала пересоздаёт схему `lab8`, включая её данные. `05_test_data.sql` рассчитан на однократное наполнение после `02_seed.sql`.

## Проверка и CRUD

В `02_seed.sql` есть 5 заявок, связанные данные и примеры NULL. Персональные данные тестовых пользователей условные. В `03_integrity.sql` проверяются ожидаемые ошибки PostgreSQL и действия RESTRICT, CASCADE, SET NULL. Тестовые изменения откатываются. `04_crud.sql` показывает создание, чтение списка и одной заявки, изменение, удаление и проверку результата, а также JOIN с клиентами и LEFT JOIN с исполнителями.

```sql
SELECT r.id, r.title, c.name AS client, e.name AS executor
FROM lab8.repairs AS r
JOIN lab8.clients AS c ON c.id = r.client_id
LEFT JOIN lab8.executors AS e ON e.id = r.executor_id
WHERE r.status = 'in_progress' AND r.client_id = 1
ORDER BY r.created_at DESC, r.id DESC;
```

Этот запрос соответствует выборке `GET /api/repairs?status=in_progress&client_id=1`. LEFT JOIN оставляет записи, которым ещё не назначили исполнителя. Файл дополнительно содержит выборку по категории и сводку по статусам. Подключение PHP к базе относится к следующему заданию.

[Структура](images/01-tables.png) · [Проверка ограничений](images/03-integrity.png) · [CRUD](images/04-crud.png)

## Оптимизация

Для сравнения добавлены 150 000 тестовых заявок. С исходными записями в таблице 150 005 строк. Скрипт выполняет одинаковый SELECT до и после создания нужного индекса. Время приведено для одного запуска PostgreSQL 17.12 и зависит от данных, состояния кэша и компьютера.

| Запрос | Индекс | План до → после | До, мс | После, мс | Отношение |
|---|---|---|---:|---:|---:|
| Заявки клиента | `idx_repairs_client_date` | Seq Scan → Index Scan | 9.012 | 0.055 | 163.9× |
| Очередь исполнителя | `idx_repairs_executor_status_date` | Seq Scan → Index Scan | 7.379 | 0.054 | 136.6× |
| Срочные заявки в новом периоде | `idx_repairs_priority_date` | Seq Scan → Index Scan | 8.296 | 0.058 | 143.0× |

[Полные планы с BUFFERS](docs/explain.txt) · [Запрос 1](images/06-plan-1.png) · [Запрос 2](images/06-plan-2.png) · [Запрос 3](images/06-plan-3.png)

Для массового подсчёта `done` условию подходит большая часть строк, поэтому сплошное чтение оправдано. Поиск `ILIKE '%12500%'` также читает таблицу: построенные B-tree индексы предназначены для фильтров по клиенту, исполнителю, статусу и приоритету.

## Вывод

Схема хранит заявки и связанные данные в семи таблицах. Проверено, что ограничениями отклоняются недопустимые вставки, изменения и удаления. Для выборок по клиенту, очереди исполнителя и срочным заявкам результат подтверждён планами до и после индекса. В дополнительном `07_view.sql` представление `executor_workload` показывает исполнителям текущую нагрузку, включая ноль открытых заявок.

Учебный пример «Задачи команды» сохранён отдельным коммитом перед переносом на заявку на ремонт. См. [описание практики](PRACTICE.md).
