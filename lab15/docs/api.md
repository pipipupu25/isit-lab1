# API заявок на ремонт

После входа передавайте Authorization: Bearer <токен>. Данные и ошибки передаются в JSON. 401 означает отсутствие действующего входа, 403 — ограничение роли, 422 — ошибку входных полей. POST /api/repairs принимает service_area_id, title, description, priority и due_date. Успешное создание возвращает 201 и Location.

| Метод | Путь |
|---|---|
| POST | `/api/auth/login` |
| GET | `/api/auth/me` |
| POST | `/api/auth/logout` |
| GET | `/api/repairs` |
| POST | `/api/repairs` |
| GET | `/api/repairs/{id}` |
| PUT | `/api/repairs/{id}` |
| PATCH | `/api/repairs/{id}` |
| DELETE | `/api/repairs/{id}` |
| GET | `/api/service_areas` |
| POST | `/api/service_areas` |
| GET | `/api/service_areas/{id}` |
| PUT | `/api/service_areas/{id}` |
| PATCH | `/api/service_areas/{id}` |
| DELETE | `/api/service_areas/{id}` |
| GET | `/api/service_areas/{id}/repairs` |
| GET | `/api/reports/summary` |
| POST | `/api/reports` |
| GET | `/api/reports/{id}` |
| GET | `/api/reports/{id}/download` |
| GET | `/api/notifications` |
| GET | `/api/users` |
| POST | `/api/users` |
| GET | `/api/users/{id}` |
| PUT | `/api/users/{id}` |
| PATCH | `/api/users/{id}` |
| DELETE | `/api/users/{id}` |
| GET | `/api/events` |
| GET | `/api/debug/error` |
| GET | `/api/search` |
| POST | `/api/repairs/{id}/ai/summary` |
| POST | `/api/repairs/{id}/ai/classify` |
| POST | `/api/service_areas/{id}/ai/summary` |
| POST | `/api/ai/describe` |
| POST | `/api/ai/ask` |
| GET | `/api/ai/jobs/{id}` |
| GET | `/api/ai/status` |
