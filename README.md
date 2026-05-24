# MedodsTaskTracker

API-модуль трекера рабочих задач для медицинской информационной системы.

## Технологии

- Ruby 3.4.x
- Rails 8.1.x
- PostgreSQL 16
- Docker / Docker Compose
- `state_machines-activerecord` для статусов задач
- swagger API документация

## Быстрый старт

### 1. Запустить Docker

```bash
docker compose up --build
```

### 2. Создать, мигрировать и заполнить базу данных

В другом терминале:

```bash
docker compose run --rm web bundle exec rails db:create db:migrate db:seed
```

`seed` создает обязательные системные теги

## Swagger API документация

- Документация генерируется с помощью rswag
- Готовый Swagger доступен в UI по адресу:
  - `http://localhost:3000/api-docs`
- Файл спецификации находится в:
  - `swagger/v1/swagger.yaml`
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

## Тесты

```bash
docker compose exec web bundle exec rspec
```

Тестовое покрытие включает:

- request/rswag specs для API и Swagger-документации;
- model specs для валидаций и ограничений;
- service specs для логики генерации повторений.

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
- recurrence_ends_on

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

## Допущения и проектные решения

- Параметры дат в API парсятся через `Date.iso8601`, поэтому API принимает даты только в формате `YYYY-MM-DD`.

- Endpoint списка повторений принимает обязательное окно дат `from..to`. Размер окна ограничен 31 днем, чтобы избежать генерации слишком большого количества повторений и защититься от проблемы бесконечности.

- При получении повторений задачи предварительно фильтруются по `due_date` и `recurrence_ends_on`: задачи, которые точно не могут попасть в запрошенное окно, не обрабатываются.

- Сохраненные `TaskOccurrence` для выбранного окна загружаются одним запросом и передаются в `OccurrenceBuilder`, чтобы избежать N+1-запросов.

- Для повторяющихся задач база хранит правило повторения, а не заранее созданные записи на все будущие даты. Каждое повторение генерируется только для запрошенного интервала `from..to`.

- Конкретные экземпляры задачи (`TaskOccurrence`) создаются и сохраняются в БД только тогда, когда у экземпляра появляется собственный статус или изменение, отличное от базовой задачи.

- Если экземпляр задачи для конкретной даты не имеет своего `TaskOccurrence`, его статус вычисляется из основной задачи (`Task.status`).

- Для задач без даты окончания (`recurrence_ends_on = nil`) повторения считаются потенциально бесконечными, но API всегда генерирует их только внутри запрошенного окна.

- Для `specific_dates` даты хранятся в массиве `recurrence_dates`, а для `daily`, `monthly`, `even_days`/`odd_days` используются правила расчёта.

- Уникальность критичных связей защищена на уровне базы данных: `tags.name`, `task_tags(task_id, tag_id)`, `task_occurrences(task_id, occurrence_date)`.

- Системные теги `отчетность`, `операции`, `звонок` создаются через seed и защищены от удаления/изменения.

- Для типа `monthly` поле `recurrence_day_of_month` валидируется в диапазоне `1..31`; месяцы, в которых такого числа нет, пропускаются.

- В API для создания/обновления задачи клиент передаёт только данные задачи; поля `id`, `created_at`, `updated_at` генерируются сервером и не обязаны присутствовать в запросе.
