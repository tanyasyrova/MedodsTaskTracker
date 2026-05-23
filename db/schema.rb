# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_05_23_062931) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "tags", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name"
    t.boolean "system"
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_tags_on_name", unique: true
  end

  create_table "task_occurrences", force: :cascade do |t|
    t.boolean "canceled"
    t.datetime "created_at", null: false
    t.date "occurrence_date"
    t.time "shifted_time"
    t.string "status"
    t.bigint "task_id", null: false
    t.datetime "updated_at", null: false
    t.index ["task_id", "occurrence_date"], name: "index_task_occurrences_on_task_id_and_occurrence_date", unique: true
    t.index ["task_id"], name: "index_task_occurrences_on_task_id"
  end

  create_table "task_tags", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "tag_id", null: false
    t.bigint "task_id", null: false
    t.datetime "updated_at", null: false
    t.index ["tag_id"], name: "index_task_tags_on_tag_id"
    t.index ["task_id", "tag_id"], name: "index_task_tags_on_task_id_and_tag_id", unique: true
    t.index ["task_id"], name: "index_task_tags_on_task_id"
  end

  create_table "tasks", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.date "due_date"
    t.date "recurrence_dates", default: [], array: true
    t.integer "recurrence_day_of_month"
    t.date "recurrence_ends_on"
    t.integer "recurrence_interval"
    t.string "recurrence_type"
    t.string "status"
    t.string "title"
    t.datetime "updated_at", null: false
  end

  add_foreign_key "task_occurrences", "tasks"
  add_foreign_key "task_tags", "tags"
  add_foreign_key "task_tags", "tasks"
end
