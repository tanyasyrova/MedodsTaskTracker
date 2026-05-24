# frozen_string_literal: true

require 'rails_helper'

RSpec.configure do |config|
  config.openapi_root = Rails.root.join('swagger').to_s

  config.openapi_specs = {
    'v1/swagger.yaml' => {
      openapi: '3.0.1',
      info: {
        title: 'MedodsTaskTracker API',
        version: 'v1',
        description: 'API для трекера рабочих задач медицинской информационной системы'
      },
      paths: {},
      servers: [
        {
          url: 'http://localhost:3000',
          description: 'Development server'
        }
      ],
      components: {
        schemas: {
          Task: {
            type: :object,
            properties: {
              id: { type: :integer },
              title: { type: :string },
              description: { type: :string },
              due_date: { type: :string, format: :date },
              status: { type: :string },
              recurrence_type: { type: :string },
              recurrence_interval: { type: :integer, nullable: true },
              recurrence_day_of_month: { type: :integer, nullable: true, minimum: 1, maximum: 31 },
              recurrence_dates: { type: :array, items: { type: :string, format: :date } },
              recurrence_ends_on: { type: :string, format: :date, nullable: true },
              created_at: { type: :string, format: :date_time },
              updated_at: { type: :string, format: :date_time }
            },
            required: %w[id title due_date status recurrence_type]
          },
          TaskInput: {
            type: :object,
            properties: {
              title: { type: :string },
              description: { type: :string },
              due_date: { type: :string, format: :date },
              status: { type: :string },
              recurrence_type: { type: :string },
              recurrence_interval: { type: :integer, nullable: true },
              recurrence_day_of_month: { type: :integer, nullable: true, minimum: 1, maximum: 31 },
              recurrence_dates: { type: :array, items: { type: :string, format: :date } },
              recurrence_ends_on: { type: :string, format: :date, nullable: true }
            },
            required: %w[title due_date status recurrence_type]
          },
          TaskUpdateInput: {
            type: :object,
            properties: {
              title: { type: :string },
              description: { type: :string },
              due_date: { type: :string, format: :date },
              status: { type: :string },
              recurrence_type: { type: :string },
              recurrence_interval: { type: :integer, nullable: true },
              recurrence_day_of_month: { type: :integer, nullable: true, minimum: 1, maximum: 31 },
              recurrence_dates: { type: :array, items: { type: :string, format: :date } },
              recurrence_ends_on: { type: :string, format: :date, nullable: true }
            }
          },
          TaskOccurrence: {
            type: :object,
            properties: {
              task_id: { type: :integer },
              title: { type: :string },
              description: { type: :string },
              occurrence_date: { type: :string, format: :date },
              status: { type: :string },
              persisted: { type: :boolean },
              occurrence_id: { type: :integer }
            }
          },
          Tag: {
            type: :object,
            properties: {
              id: { type: :integer },
              name: { type: :string },
              system: { type: :boolean },
              created_at: { type: :string, format: :date_time },
              updated_at: { type: :string, format: :date_time }
            }
          },
          Error: {
            type: :object,
            properties: {
              errors: {
                type: :array,
                items: { type: :string },
                description: "Array of error messages"
              }
            }
          }
        }
      }
    }
  }

  config.openapi_format = :yaml
end
