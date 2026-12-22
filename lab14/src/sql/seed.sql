-- =====================================================================
-- Лабораторная работа №12. Тестовые данные (те же участники, проекты и задачи, что в лабораторной работе №7)
-- Пароль всех участников: 123456 (в таблице лежит его хеш).
-- =====================================================================

INSERT INTO users (name, email, role, password_hash) VALUES
    ('Анна Петрова',  'anna@example.com',  'manager',   '$2y$10$MR6Rb8Xjvy/Y6fBO.7olyOTGEZ7LY1A7IwRn.ongWgKO.gLtV/Vsa'),
    ('Игорь Смирнов', 'igor@example.com',  'developer', '$2y$10$MR6Rb8Xjvy/Y6fBO.7olyOTGEZ7LY1A7IwRn.ongWgKO.gLtV/Vsa'),
    ('Мария Волкова', 'maria@example.com', 'tester',    '$2y$10$MR6Rb8Xjvy/Y6fBO.7olyOTGEZ7LY1A7IwRn.ongWgKO.gLtV/Vsa');

INSERT INTO service_areas (title, description) VALUES
    ('Основной корпус',        'Заявки по этажам основного корпуса'),
    ('Учебный корпус', 'Ремонт аудиторий и инженерных систем'),
    ('Административный корпус',    'Заявки по кабинетам сотрудников');

INSERT INTO repairs (service_area_id, title, description, status, priority, due_date) VALUES
    (1, 'Осмотреть протекающий кран',          'Проверить прокладку в кабинете 104',                  'done',        'high',   '2026-10-01'),
    (1, 'Заполнить форму осмотра светильника',     'Зафиксировать замену лампы и направить акт на почту',  'in_progress', 'medium', '2026-10-10'),
    (1, 'Заменить крепление двери', '',                                    'new',         'low',    '2026-10-15'),
    (2, 'Заменить экран терморегулятора',    'Экран терморегулятора не включается',              'done',        'high',   '2026-09-28'),
    (2, 'Отрегулировать вентиляцию',          'Вытяжка шумит при запуске',            'in_progress', 'high',   '2026-10-12'),
    (2, 'Настроить сигнализацию',               'Проверить датчик в серверной',                       'new',         'medium', '2026-10-25'),
    (3, 'Проверить розетки в кабинете',  '',                                    'new',         'medium', '2026-10-08');

-- Записи предметной области с условными контактами.
INSERT INTO clients(name, phone) VALUES
 ('Анна Иванова', '+7 000 100-00-01'),('Борис Петров', '+7 000 100-00-02');
INSERT INTO executors(name, specialization, phone) VALUES
 ('Николай Волков', 'сантехника', NULL),('Елена Соколова', 'электрика', NULL);
UPDATE repairs SET client_id=1,executor_id=1,asset_location='Кабинет 104' WHERE id=1;
UPDATE repairs SET client_id=2,executor_id=2,asset_location='Аудитория 205' WHERE id=2;
