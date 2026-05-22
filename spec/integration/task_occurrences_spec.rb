require "swagger_helper"

RSpec.describe "Task Occurrences API", type: :request do
  path "/api/v1/task_occurrences" do
    get "List task occurrences within a date range" do
      tags "Task Occurrences"
      produces "application/json"

      parameter name: :from, in: :query, type: :string, format: :date, required: true, description: "Start date (YYYY-MM-DD)"
      parameter name: :to, in: :query, type: :string, format: :date, required: true, description: "End date (YYYY-MM-DD)"

      response "200", "successful" do
        schema type: :array, items: { "$ref" => "#/components/schemas/TaskOccurrence" }
        run_test!
      end

      response "400", "missing required parameters" do
        schema "$ref" => "#/components/schemas/Error"
        run_test!
      end
    end
  end

  path "/api/v1/tasks/{task_id}/occurrences/{date}/{event}" do
    patch "Update occurrence status" do
      tags "Task Occurrences"
      produces "application/json"

      parameter name: :task_id, in: :path, type: :integer, required: true, description: "Task ID"
      parameter name: :date, in: :path, type: :string, format: :date, required: true, description: "Occurrence date (YYYY-MM-DD)"
      parameter name: :event, in: :path, type: :string, required: true,
        description: "State machine event (start, complete, cancel, reopen)",
        enum: %w[start complete cancel reopen]

      response "200", "status updated" do
        schema "$ref" => "#/components/schemas/TaskOccurrence"
        run_test!
      end

      response "404", "task not found" do
        run_test!
      end

      response "400", "invalid event" do
        schema "$ref" => "#/components/schemas/Error"
        run_test!
      end
    end
  end
end
