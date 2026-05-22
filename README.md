# MedodsTaskTracker

API-модуль трекера рабочих задач для медицинской информационной системы.

## Технологии

- Ruby 3.4.x
- Rails 8.1.x
- PostgreSQL 16
- Docker / Docker Compose
- `state_machines-activerecord` для статусов задач
- swagger API докумпентация

## Быстрый старт

### 1. Запустить Docker

```bash
docker compose up --build
```

### 2. Создать и мигрировать базу данных

В другом терминале:

```bash
docker compose run --rm web bundle exec rails db:create db:migrate
```

## Swagger API документация

- Документация генерируется с помощью rswag
- Готовый Swagger доступен в UI по адресу:
  - `http://localhost:3000/api-docs`
- Файл спецификации находится в:
  - swagger.yaml
- Генерация документации:

```bash
docker compose run --rm web bundle exec rails rswag:specs:swaggerize
```

**Что документируется**

- GET /api/v1/tasks
- GET /api/v1/tasks/:id
- POST /api/v1/tasks
- PATCH /api/v1/tasks/:id
- DELETE /api/v1/tasks/:id
- POST /api/v1/tasks/:task_id/tags/:tag_id
- DELETE /api/v1/tasks/:task_id/tags/:tag_id
- GET /api/v1/task_occurrences?from=YYYY-MM-DD&to=YYYY-MM-DD
- PATCH /api/v1/tasks/:task_id/occurrences/:date/:event

## Поддерживаемые endpoints

### Задачи

- GET /api/v1/tasks
- GET /api/v1/tasks/:id
- POST /api/v1/tasks
- PATCH /api/v1/tasks/:id
- DELETE /api/v1/tasks/:id

### Метки (теги)

- POST /api/v1/tasks/:task_id/tags/:tag_id
- DELETE /api/v1/tasks/:task_id/tags/:tag_id

### Экземпляры повторяющихся задач

- GET /api/v1/task_occurrences?from=YYYY-MM-DD&to=YYYY-MM-DD
- PATCH /api/v1/tasks/:task_id/occurrences/:date/:event

## Особенности реализации

### CRUD задач

Задача содержит:

- title
- description
- due_date
- status
- recurrence_type

### Теги

- Поддерживается связь `Task` ⇄ `Tag` через `TaskTag`
- Системные теги:
  - отчетность
  - операции
  - звонок
- Системные теги нельзя изменять и нельзя удалять

### Периодичность задач

Поддерживаются типы:

- `none`
- `daily`
- `monthly`
- `specific_dates`
- `even_days`
- `odd_days`

Рекуррентные задачи хранят правила, а не все сгенерированные даты, чтобы избежать бесконечного роста.

### Независимые экземпляры

Для конкретных дней используется модель `TaskOccurrence`:

- каждый день имеет собственный `occurrence_date`
- статус `status` хранится независимо
- возможные переходы:
  - `planned`
  - `in_progress`
  - `done`
  - `canceled`

## Примеры

### Создать задачу

```bash
curl -X POST http://localhost:3000/api/v1/tasks \
 -H "Content-Type: application/json" \
 -d '{
"task": {
"title": "Ежедневный обход",
"description": "Обход палат",
"due_date": "2026-05-21",
"status": "planned",
"recurrence_type": "daily",
"recurrence_interval": 1,
"recurrence_ends_on": "2026-06-21"
}
}'
```

### Фильтрация задач

```bash
curl "http://localhost:3000/api/v1/tasks?status=planned&due_date_from=2026-05-20&due_date_to=2026-05-21"
```

### Добавить тег к задаче

```bash
curl -X POST http://localhost:3000/api/v1/tasks/1/tags/1
```

### Получить повторения задач

```bash
curl "http://localhost:3000/api/v1/task_occurrences?from=2026-05-20&to=2026-05-30"
```

### Обновить статус конкретного экземпляра

```bash
curl -X PATCH http://localhost:3000/api/v1/tasks/1/occurrences/2026-05-21/complete
```

## Структура данных

### Task

- title
- description
- due_date
- status
- recurrence_type
- recurrence_interval
- recurrence_day_of_month
- recurrence_dates
  -recurrence_ends_on

### TaskOccurrence

- task_id
- occurrence_date
- status
- shifted_time
- canceled

### Tag

- name
- system

### TaskTag

- task_id
- tag_id

---

## Предположения

- Периодичность задач хранится как правило, а не как набор заранее созданных дат. Каждое повторение генерируется только для запрошенного интервала from..to.
- Из-за этого приложение не создаёт бесконечно много записи в базе: рекуррентные задачи генерируются «на лету» только при запросе.
- Конкретные экземпляры задачи (`TaskOccurrence`) создаются и сохраняются в БД только тогда, когда у экземпляра появляется собственный статус или изменение, отличное от базовой задачи.
- Если экземпляр задачи для конкретной даты не имеет своего `TaskOccurrence`, его статус вычисляется из основной задачи (Task.status).
- Для `specific_dates` даты хранятся в массиве `recurrence_dates`, а для `daily`, `monthly`, `even_days`/`odd_days` используются правила расчёта.
- `recurrence_ends_on` — необязательное поле. Если его нет, задача считается бесконечной, но всё равно ограничивается диапазоном запроса.
- Системные теги `отчетность`, `операции`, `звонок` создаются через seed и защищены от удаления/изменения.
- В API для создания/обновления задачи клиент передаёт только данные задачи; поля `id`, `created_at`, `updated_at` генерируются сервером и не обязаны присутствовать в запросе.
