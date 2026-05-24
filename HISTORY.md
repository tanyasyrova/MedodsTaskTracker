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

### 7. CodeReview with Codex

Ниже приведен пример одного из запросов к Codex после первой реализации проекта. Ответ использовался как список замечаний для последующей доработки.

**Промпт:**
Мы сейчас в репозитории в котором реализовано тестовое задание. Описание задания ниже по тексту.
Сделай код ревью, проверь качество и полноту выполнения ТЗ, проверь архитектуру, чистоту кода, нет ли проблем с производительностью и безопасностью, на сколько хорошее покрытие тестами.

**Ответ:**

High: Возможен бесконечный цикл и DoS в daily-рекуррентности при recurrence_interval <= 0 (while никогда не завершится). Нет валидации интервала на уровне модели. occurrence_builder.rb (line 55), occurrence_builder.rb (line 60), task.rb (line 15)

High: PATCH /occurrences/:date/:event может падать с 500 на повторном/некорректном переходе статуса, потому что вызывается bang-метод state machine без обработки StateMachines::InvalidTransition. task_occurrences_controller.rb (line 23)

High: Для monthly/even_days/odd_days генерация игнорирует дату старта задачи (due_date) и может отдавать инстансы до начала задачи. occurrence_builder.rb (line 68), occurrence_builder.rb (line 84), occurrence_builder.rb (line 48)

High: Нет DB-ограничений уникальности для критичных связей, возможны дубли при гонках: task_occurrences(task_id, occurrence_date), task_tags(task_id, tag_id), tags.name. schema.rb (line 24), schema.rb (line 35), schema.rb (line 17)

Medium: Endpoint списка повторений плохо масштабируется: загружает все задачи, затем делает дополнительные запросы по каждой задаче (N+1), плюс нет ограничения окна from..to. task_occurrences_controller.rb (line 8), task_occurrences_controller.rb (line 9), occurrence_builder.rb (line 90)

Medium: Нет валидации recurrence_day_of_month (1..31). При 0 будет Date::Error и 500. occurrence_builder.rb (line 69), occurrence_builder.rb (line 75), task.rb (line 18)

Medium: Обязательные системные теги реализованы через seed, но в quick-start не запускается db:seed, поэтому после инструкции из README теги могут отсутствовать (неполное выполнение ТЗ). README.md (line 27), seeds.rb (line 1)

Medium: Тестовое покрытие слабое: только 2 rswag-файла, нет unit/model/service тестов recurring-логики и валидаций. CI не запускает rspec. tasks_spec.rb (line 1), task_occurrences_spec.rb (line 1), ci.yml (line 8)

Medium: Тесты/приложение не стартуют без обязательных DATABASE\_\* env vars, что ломает локальный DX и автоматический запуск без явной подготовки окружения. database.yml (line 4)

Low: Swagger не полностью консистентен с API: в Task требуются id/recurrence_type для create/update, и enum у path-параметра event описан не в schema. swagger.yaml (line 317), swagger.yaml (line 67), README.md (line 208)

Покрытие ТЗ
Базовый CRUD и фильтрация реализованы, но есть пробелы в валидациях и устойчивости.
Теги и связь many-to-many реализованы, защита системных тегов есть, но их наличие после documented setup не гарантировано.
Повторяемость реализована архитектурно верно (правила + occurrence), но есть критичные edge-case баги и риски производительности.
Обязательные артефакты (README, swagger, HISTORY.md) присутствуют.

**По итогам этого review были внесены доработки:**

- добавлены DB unique indexes для `tags.name`, `task_tags(task_id, tag_id)`, `task_occurrences(task_id, occurrence_date)`;
- добавлена валидация `recurrence_interval` и `recurrence_day_of_month`;
- endpoint списка occurrences ограничен окном дат и оптимизирован от N+1;
- `TaskOccurrence` статусы обрабатываются через state machine с обработкой невалидных переходов;
- quick-start дополнен запуском `db:seed`;
- добавлены model/service specs и запуск RSpec в CI;
- Swagger-схемы разделены на input/output.
