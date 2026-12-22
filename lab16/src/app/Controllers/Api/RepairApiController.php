<?php
// app/Controllers/Api/RepairApiController.php — REST API ресурса «задачи» (/api/repairs).
// Все адреса API защищены входом (public/index.php); удалять задачи может только руководитель.

declare(strict_types=1);

namespace App\Controllers\Api;

use App\Core\Events;
use App\Jobs\Jobs;
use App\Models\CachedRepairRepository;
use App\Models\ServiceAreaRepository;
use App\Models\RepairRepository;

final class RepairApiController
{
    private RepairRepository $repairs;
    private ServiceAreaRepository $service_areas;

    public function __construct()
    {
        $this->repairs = new CachedRepairRepository();          // задачи с кешем (вместо обычного RepairRepository)
        $this->service_areas = new ServiceAreaRepository();
    }

    // GET /api/repairs  или  GET /api/repairs?status=done&service_area_id=1&q=форма&sort=-id&limit=50&offset=100
    //   status, service_area_id — фильтры; q — поиск по названию; sort — сортировка (id, title, due_date; «-» — по убыванию);
    //   limit (по умолчанию 100, не больше 500) и offset — постраничный вывод. Общее число задач — в заголовке X-Total-Count.
    public function index(): void
    {
        $status = is_string($_GET['status'] ?? null) ? $_GET['status'] : '';
        $projectId = is_string($_GET['service_area_id'] ?? null) && $_GET['service_area_id'] !== '' ? (int) $_GET['service_area_id'] : null;
        $q = is_string($_GET['q'] ?? null) ? trim($_GET['q']) : '';
        $sort = is_string($_GET['sort'] ?? null) ? $_GET['sort'] : '';
        $limit = is_string($_GET['limit'] ?? null) && ctype_digit($_GET['limit']) ? min(max((int) $_GET['limit'], 1), 500) : 100;
        $offset = is_string($_GET['offset'] ?? null) && ctype_digit($_GET['offset']) ? (int) $_GET['offset'] : 0;

        $result = $this->repairs->list($status, $projectId, $q, $sort, $limit, $offset);
        header('X-Total-Count: ' . $result['total']);
        json_response($result['rows']);
    }

    // GET /api/repairs/5
    public function show(string $id): void
    {
        $task = $this->repairs->find((int) $id);
        if ($task === null) {
            json_error('Заявка не найдена', 404);
        }
        json_response($task);
    }

    // POST /api/repairs
    public function store(): void
    {
        $data = json_input();
        $data += ['description' => '', 'status' => 'new', 'priority' => 'medium', 'due_date' => null];   // значения по умолчанию

        $errors = $this->validate($data);
        if ($errors) {
            json_error('Ошибка проверки данных', 422, $errors);
        }

        $task = $this->repairs->add($this->clean($data));
        Events::log('task_created', 'Создана задача «' . $task['title'] . '»', [
            'entity_type' => 'task',
            'entity_id'   => $task['id'],
            'details'     => ['service_area_id' => $task['service_area_id'], 'title' => $task['title']],
        ]);
        Jobs::dispatch('search_index', ['repair_id' => $task['id']]);     // поисковая копия обновится в фоне, ответ пользователю не ждёт OpenSearch
        header('Location: /api/repairs/' . $task['id']);
        json_response($task, 201);
    }

    // PUT или PATCH /api/repairs/5
    public function update(string $id): void
    {
        $task = $this->repairs->find((int) $id);
        if ($task === null) {
            json_error('Заявка не найдена', 404);
        }

        $data = array_merge($task, json_input());
        $errors = $this->validate($data);
        if ($errors) {
            json_error('Ошибка проверки данных', 422, $errors);
        }

        $updated = $this->repairs->update($task['id'], $this->clean($data));

        if ($updated['status'] !== $task['status']) {          // уведомляем только о смене статуса, а не о любой правке
            $actor = current_user();
            $jobId = Jobs::dispatch('notification', [          // в очередь кладём только нужное: номера и тексты, а не целые записи
                'repair_id'    => $updated['id'],
                'title'      => $updated['title'],
                'old_status' => $task['status'],
                'new_status' => $updated['status'],
                'actor_id'   => $actor['id'],
                'actor_name' => $actor['name'],
            ]);
            if ($jobId !== null) {
                header('X-Job-Id: ' . $jobId);                 // номер задачи в очереди: удобно искать в журнале воркера
            }
        }

        $changed = [];                                                            // какие поля изменились
        foreach (['service_area_id', 'title', 'description', 'status', 'priority', 'due_date'] as $field) {
            if (($task[$field] ?? null) != ($updated[$field] ?? null)) {
                $changed[] = $field;
            }
        }
        Events::log('task_updated', 'Изменена задача №' . $updated['id'] . ' (' . ($changed ? implode(', ', $changed) : 'без изменений') . ')', [
            'entity_type' => 'task',
            'entity_id'   => $updated['id'],
            'details'     => ['changed' => $changed, 'status' => [$task['status'], $updated['status']]],
        ]);
        if ($changed) {                                                 // что-то действительно изменилось: обновляем поисковую копию
            Jobs::dispatch('search_index', ['repair_id' => $updated['id']]);
        }

        json_response($updated);
    }

    // DELETE /api/repairs/5 — только руководитель (manager)
    public function destroy(string $id): void
    {
        require_role('manager');                           // другая роль — ответ 403
        $task = $this->repairs->find((int) $id);             // название нужно для журнала: после удаления его уже не найти
        if (!$this->repairs->delete((int) $id)) {
            json_error('Заявка не найдена', 404);
        }
        Events::log('task_deleted', 'Удалена задача №' . (int) $id . ($task ? ' «' . $task['title'] . '»' : ''), [
            'entity_type' => 'task',
            'entity_id'   => (int) $id,
            'details'     => ['title' => $task['title'] ?? null],
        ]);
        Jobs::dispatch('search_index', ['repair_id' => (int) $id]);       // воркер увидит, что задачи в базе уже нет, и удалит её из поиска
        no_content();
    }

    // Оставляет только известные поля (лишние, присланные клиентом, отбрасываются)
    private function clean(array $data): array
    {
        return [
            'service_area_id'  => (int) $data['service_area_id'],
            'title'       => trim($data['title']),
            'description' => trim((string) ($data['description'] ?? '')),
            'status'      => $data['status'],
            'priority'    => $data['priority'],
            'due_date'    => $data['due_date'],
        ];
    }

    // Проверка данных: массив ошибок «поле => сообщение»
    private function validate(array $data): array
    {
        $errors = [];
        if (!is_string($data['title'] ?? null) || mb_strlen(trim($data['title'])) < 3) {
            $errors['title'] = 'Название — не короче 3 символов';
        }
        if (isset($data['description']) && (!is_string($data['description']) || mb_strlen($data['description']) > 1000)) {
            $errors['description'] = 'Описание — строка не длиннее 1000 символов';
        }
        if (!is_int($data['service_area_id'] ?? null) || $this->service_areas->find($data['service_area_id']) === null) {
            $errors['service_area_id'] = 'Проекта с таким номером нет';
        }
        if (!in_array($data['status'] ?? null, ['new', 'in_progress', 'done'], true)) {
            $errors['status'] = 'Статус: new, in_progress или done';
        }
        if (!in_array($data['priority'] ?? null, ['low', 'medium', 'high'], true)) {
            $errors['priority'] = 'Приоритет: low, medium или high';
        }
        $due = $data['due_date'] ?? null;
        if ($due !== null && (!is_string($due) || !preg_match('/^\d{4}-\d{2}-\d{2}$/', $due))) {
            $errors['due_date'] = 'Дата в формате ГГГГ-ММ-ДД или null';
        }
        return $errors;
    }
}
