# HISTORY.md

## Использование LLM при выполнении тестового задания

В процессе выполнения тестового задания использовался ChatGPT/Codex для обсуждения архитектуры, Docker-конфигурации, Swagger/OpenAPI документации и отдельных Ruby on Rails решений.

---

## Основные обсуждаемые темы

### 1. Архитектура проекта

Обсуждалась структура приложения Ruby on Rails API:

Было предложено использовать следующие модели:

- `Task`
- `Tag`
- `TaskTag`
- `TaskOccurrence`

---

### 2. Повторяемость задач

Обсуждалась реализация recurring logic без создания бесконечного количества записей в БД.

Было предложено:

- хранить правило повторяемости в `Task`;
- хранить состояние конкретного повторения в `TaskOccurrence`;
- генерировать occurrences только в рамках запрошенного периода (`from..to`);
- реализовать отдельный сервис:

```ruby
RecurringTasks::OccurrenceBuilder
```

### 3. State Machine

Для управления статусами TaskOccurrence использовался gem:

```bash
state_machines-activerecord
```

Обсуждалась реализация workflow:

- planned
- in_progress
- done
- canceled

События:

- start
- complete
- cancel
- reopen

### 4. CRUD API и routing

Обсуждалась реализация:

- GET /api/v1/tasks
- GET /api/v1/tasks/:id
- POST /api/v1/tasks
- PATCH /api/v1/tasks/:id
- DELETE /api/v1/tasks/:id

### 5. Tags API

Реализованы endpoints:

- POST /api/v1/tasks/:task_id/tags/:tag_id
- DELETE /api/v1/tasks/:task_id/tags/:tag_id

### 6. Swagger / OpenAPI / rswag

Обсуждалась генерация Swagger документации через:

- rswag-api
- rswag-ui
- rswag-specs

Финальная реализация, структура проекта и бизнес-логика принимались и дорабатывались вручную.
