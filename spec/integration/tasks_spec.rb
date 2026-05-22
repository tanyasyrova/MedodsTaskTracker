require "swagger_helper"

RSpec.describe "Tasks API", type: :request do
  path "/api/v1/tasks" do
    get "List tasks" do
      tags "Tasks"
      produces "application/json"
      parameter name: :status, in: :query, type: :string
      parameter name: :due_date_from, in: :query, type: :string, format: :date
      parameter name: :due_date_to, in: :query, type: :string, format: :date

      response "200", "successful" do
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
          task: { "$ref" => "#/components/schemas/Task" }
        },
        required: [ "task" ]
      }

      response "201", "created" do
        schema "$ref" => "#/components/schemas/Task"
        run_test!
      end

      response "422", "invalid parameters" do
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
        schema "$ref" => "#/components/schemas/Task"
        run_test!
      end

      response "404", "task not found" do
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
          task: { "$ref" => "#/components/schemas/Task" }
        },
        required: [ "task" ]
      }

      response "200", "task updated" do
        schema "$ref" => "#/components/schemas/Task"
        run_test!
      end

      response "404", "task not found" do
        run_test!
      end

      response "422", "invalid parameters" do
        schema "$ref" => "#/components/schemas/Error"
        run_test!
      end
    end

    delete "Delete a task" do
      tags "Tasks"
      parameter name: :id, in: :path, type: :integer, required: true, description: "Task ID"

      response "204", "task deleted" do
        run_test!
      end

      response "404", "task not found" do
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
        schema type: :array, items: { "$ref" => "#/components/schemas/Tag" }
        run_test!
      end

      response "404", "task or tag not found" do
        run_test!
      end

      response "422", "tag already added" do
        schema "$ref" => "#/components/schemas/Error"
        run_test!
      end
    end

    delete "Remove a tag from a task" do
      tags "Tags"
      parameter name: :task_id, in: :path, type: :integer, required: true, description: "Task ID"
      parameter name: :tag_id, in: :path, type: :integer, required: true, description: "Tag ID"

      response "204", "tag removed" do
        run_test!
      end

      response "404", "task or tag not found" do
        run_test!
      end
    end
  end
end
