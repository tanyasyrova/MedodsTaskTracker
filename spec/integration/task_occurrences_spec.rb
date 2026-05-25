require "swagger_helper"

RSpec.describe "Task Occurrences API", type: :request do
  let(:task_record) do
    Task.create!(
      title: "Daily round",
      description: "Check patients",
      due_date: "2026-05-23",
      status: "planned",
      recurrence_type: "none"
    )
  end

  path "/api/v1/task_occurrences" do
    get "List task occurrences within a date range" do
      tags "Task Occurrences"
      produces "application/json"

      parameter name: :from, in: :query, type: :string, format: :date, required: true, description: "Start date (YYYY-MM-DD)"
      parameter name: :to, in: :query, type: :string, format: :date, required: true, description: "End date (YYYY-MM-DD)"

      response "200", "successful" do
        let(:from) { "2026-05-01" }
        let(:to) { "2026-05-31" }

        schema type: :array, items: { "$ref" => "#/components/schemas/TaskOccurrence" }
        run_test!
      end

      response "400", "missing required parameters" do
        let(:from) { nil }
        let(:to) { "2026-05-31" }

        schema "$ref" => "#/components/schemas/Error"
        run_test!
      end

      response "400", "from is after to" do
        let(:from) { "2026-06-01" }
        let(:to) { "2026-05-31" }

        schema "$ref" => "#/components/schemas/Error"
        run_test!
      end

      response "400", "date range is too large" do
        let(:from) { "2026-05-01" }
        let(:to) { "2026-06-02" }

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
      parameter name: :event, in: :path, required: true,
        description: "State machine event (start, complete, cancel, reopen)",
        schema: {
          type: :string,
          enum: %w[start complete cancel reopen]
        }

      response "200", "status updated" do
        let(:task_id) { task_record.id }
        let(:date) { "2026-05-23" }
        let(:event) { "complete" }

        schema "$ref" => "#/components/schemas/TaskOccurrence"
        run_test!
      end

      response "404", "task not found" do
        let(:task_id) { 999_999 }
        let(:date) { "2026-05-23" }
        let(:event) { "complete" }

        run_test!
      end

      response "400", "invalid event" do
        let(:task_id) { task_record.id }
        let(:date) { "2026-05-23" }
        let(:event) { "unsupported" }

        schema "$ref" => "#/components/schemas/Error"
        run_test!
      end
    end
  end
end
