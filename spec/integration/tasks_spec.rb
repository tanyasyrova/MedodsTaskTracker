require "swagger_helper"

RSpec.describe "Tasks API", type: :request do
  let(:task_record) do
    Task.create!(
      title: "Prepare report",
      description: "Monthly medical report",
      due_date: "2026-05-23",
      status: "planned",
      recurrence_type: "none"
    )
  end

  let(:tag_record) { Tag.create!(name: "urgent", system: false) }

  path "/api/v1/tasks" do
    get "List tasks" do
      tags "Tasks"
      produces "application/json"
      parameter name: :status, in: :query, type: :string
      parameter name: :due_date_from, in: :query, type: :string, format: :date
      parameter name: :due_date_to, in: :query, type: :string, format: :date

      response "200", "successful" do
        let(:status) { nil }
        let(:due_date_from) { nil }
        let(:due_date_to) { nil }

        schema type: :array, items: { "$ref" => "#/components/schemas/Task" }
        run_test!
      end
    end

    post "Create a new task" do
      tags "Tasks"
      consumes "application/json"
      produces "application/json"

      parameter name: :task, in: :body, required: true, schema: {
        type: :object,
        properties: {
          task: { "$ref" => "#/components/schemas/TaskInput" }
        },
        required: [ "task" ]
      }

      response "201", "created" do
        let(:task) do
          {
            task: {
              title: "Call patient",
              description: "Follow-up call",
              due_date: "2026-05-24",
              status: "planned",
              recurrence_type: "none"
            }
          }
        end

        schema "$ref" => "#/components/schemas/Task"
        run_test!
      end

      response "422", "invalid parameters" do
        let(:task) do
          {
            task: {
              title: "Invalid monthly task",
              description: "Invalid day",
              due_date: "2026-05-23",
              status: "planned",
              recurrence_type: "monthly",
              recurrence_day_of_month: 0
            }
          }
        end

        schema "$ref" => "#/components/schemas/Error"
        run_test!
      end
    end
  end

  path "/api/v1/tasks/{id}" do
    get "Get task by ID" do
      tags "Tasks"
      produces "application/json"
      parameter name: :id, in: :path, type: :integer, required: true, description: "Task ID"

      response "200", "successful" do
        let(:id) { task_record.id }

        schema "$ref" => "#/components/schemas/Task"
        run_test!
      end

      response "404", "task not found" do
        let(:id) { 999_999 }

        run_test!
      end
    end

    patch "Update a task" do
      tags "Tasks"
      consumes "application/json"
      produces "application/json"
      parameter name: :id, in: :path, type: :integer, required: true, description: "Task ID"

      parameter name: :task, in: :body, required: true, schema: {
        type: :object,
        properties: {
          task: { "$ref" => "#/components/schemas/TaskUpdateInput" }
        },
        required: [ "task" ]
      }

      response "200", "task updated" do
        let(:id) { task_record.id }
        let(:task) do
          {
            task: {
              title: "Updated report"
            }
          }
        end

        schema "$ref" => "#/components/schemas/Task"
        run_test!
      end

      response "404", "task not found" do
        let(:id) { 999_999 }
        let(:task) do
          {
            task: {
              title: "Updated report"
            }
          }
        end

        run_test!
      end

      response "422", "invalid parameters" do
        let(:id) { task_record.id }
        let(:task) do
          {
            task: {
              title: ""
            }
          }
        end

        schema "$ref" => "#/components/schemas/Error"
        run_test!
      end
    end

    delete "Delete a task" do
      tags "Tasks"
      parameter name: :id, in: :path, type: :integer, required: true, description: "Task ID"

      response "204", "task deleted" do
        let(:id) { task_record.id }

        run_test!
      end

      response "404", "task not found" do
        let(:id) { 999_999 }

        run_test!
      end
    end
  end

  path "/api/v1/tasks/{task_id}/tags/{tag_id}" do
    post "Add a tag to a task" do
      tags "Tags"
      produces "application/json"
      parameter name: :task_id, in: :path, type: :integer, required: true, description: "Task ID"
      parameter name: :tag_id, in: :path, type: :integer, required: true, description: "Tag ID"

      response "201", "tag added" do
        let(:task_id) { task_record.id }
        let(:tag_id) { tag_record.id }

        schema type: :array, items: { "$ref" => "#/components/schemas/Tag" }
        run_test!
      end

      response "404", "task or tag not found" do
        let(:task_id) { 999_999 }
        let(:tag_id) { tag_record.id }

        run_test!
      end

      response "422", "tag already added" do
        before do
          TaskTag.create!(task: task_record, tag: tag_record)
        end

        let(:task_id) { task_record.id }
        let(:tag_id) { tag_record.id }

        schema "$ref" => "#/components/schemas/Error"
        run_test!
      end
    end

    delete "Remove a tag from a task" do
      tags "Tags"
      parameter name: :task_id, in: :path, type: :integer, required: true, description: "Task ID"
      parameter name: :tag_id, in: :path, type: :integer, required: true, description: "Tag ID"

      response "204", "tag removed" do
        before do
          TaskTag.create!(task: task_record, tag: tag_record)
        end

        let(:task_id) { task_record.id }
        let(:tag_id) { tag_record.id }

        run_test!
      end

      response "404", "task or tag not found" do
        let(:task_id) { 999_999 }
        let(:tag_id) { tag_record.id }

        run_test!
      end
    end
  end
end
