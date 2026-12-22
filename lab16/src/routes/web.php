<?php
// routes/web.php — таблица маршрутов: «какой адрес — какой контроллер и метод».
// Переменная $router создаётся в public/index.php. Все маршруты готовы.

use App\Controllers\Api\AiApiController;
use App\Controllers\Api\AuthController;
use App\Controllers\Api\DebugController;
use App\Controllers\Api\EventApiController;
use App\Controllers\Api\NotificationApiController;
use App\Controllers\Api\ServiceAreaApiController;
use App\Controllers\Api\ReportApiController;
use App\Controllers\Api\SearchApiController;
use App\Controllers\Api\RepairApiController;
use App\Controllers\Api\UserApiController;
use App\Controllers\HomeController;

$router->get('/', [HomeController::class, 'index']);       // главная отправляет в клиентское приложение /client/

// ---------- Вход и выход ----------
$router->post('/api/auth/login', [AuthController::class, 'login']);     // единственный адрес API без входа
$router->get('/api/auth/me', [AuthController::class, 'me']);
$router->post('/api/auth/logout', [AuthController::class, 'logout']);

// ---------- REST API ----------
$router->get('/api/repairs', [RepairApiController::class, 'index']);
$router->post('/api/repairs', [RepairApiController::class, 'store']);
$router->get('/api/repairs/{id}', [RepairApiController::class, 'show']);
$router->put('/api/repairs/{id}', [RepairApiController::class, 'update']);
$router->patch('/api/repairs/{id}', [RepairApiController::class, 'update']);
$router->delete('/api/repairs/{id}', [RepairApiController::class, 'destroy']);

$router->get('/api/service_areas', [ServiceAreaApiController::class, 'index']);
$router->post('/api/service_areas', [ServiceAreaApiController::class, 'store']);
$router->get('/api/service_areas/{id}', [ServiceAreaApiController::class, 'show']);
$router->put('/api/service_areas/{id}', [ServiceAreaApiController::class, 'update']);
$router->patch('/api/service_areas/{id}', [ServiceAreaApiController::class, 'update']);
$router->delete('/api/service_areas/{id}', [ServiceAreaApiController::class, 'destroy']);
$router->get('/api/service_areas/{id}/repairs', [ServiceAreaApiController::class, 'repairs']);

$router->get('/api/reports/summary', [ReportApiController::class, 'summary']);          // этот маршрут должен стоять выше /api/reports/{id}
$router->post('/api/reports', [ReportApiController::class, 'create']);                  // заказать отчёт (строится в фоне, ответ 202)
$router->get('/api/reports/{id}', [ReportApiController::class, 'show']);                // состояние заявки на отчёт
$router->get('/api/reports/{id}/download', [ReportApiController::class, 'download']);   // скачать готовый файл

$router->get('/api/notifications', [NotificationApiController::class, 'index']);        // уведомления вошедшего участника

$router->get('/api/users', [UserApiController::class, 'index']);
$router->post('/api/users', [UserApiController::class, 'store']);
$router->get('/api/users/{id}', [UserApiController::class, 'show']);
$router->put('/api/users/{id}', [UserApiController::class, 'update']);
$router->patch('/api/users/{id}', [UserApiController::class, 'update']);
$router->delete('/api/users/{id}', [UserApiController::class, 'destroy']);

// ---------- Журнал событий (лабораторная работа №12) ----------
$router->get('/api/events', [EventApiController::class, 'index']);              // просмотр журнала (только руководитель)
$router->get('/api/debug/error', [DebugController::class, 'error']);            // учебная ошибка для проверки журнала (только при debug)

// ---------- Полнотекстовый поиск (лабораторная работа №13) ----------
$router->get('/api/search', [SearchApiController::class, 'index']);            // поиск по задачам в OpenSearch

// ---------- AI-сервис (лабораторная работа №15) ----------
$router->post('/api/repairs/{id}/ai/summary', [AiApiController::class, 'summary']);              // резюме задачи
$router->post('/api/repairs/{id}/ai/classify', [AiApiController::class, 'classify']);            // совет по приоритету и тегам (JSON)
$router->post('/api/service_areas/{id}/ai/summary', [AiApiController::class, 'createProjectSummary']);   // резюме проекта в фоне (ответ 202)
$router->post('/api/ai/describe', [AiApiController::class, 'describe']);                       // описание задачи по названию
$router->post('/api/ai/ask', [AiApiController::class, 'ask']);                                 // помощник: ответ по найденным задачам
$router->get('/api/ai/jobs/{id}', [AiApiController::class, 'showJob']);                        // состояние фоновой AI-задачи
$router->get('/api/ai/status', [AiApiController::class, 'status']);                            // какой AI подключён (руководитель)
