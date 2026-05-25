class Api::V1::TaskTagsController < ApplicationController
  before_action :set_task
  before_action :set_tag

  def create
    task_tag = @task.task_tags.find_or_initialize_by(tag: @tag)

    if task_tag.persisted?
      render json: { errors: [ "Tag already added to task" ] }, status: :unprocessable_entity
    elsif task_tag.save
      render json: @task.reload.tags, status: :created
    else
      render json: { errors: task_tag.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    task_tag = @task.task_tags.find_by(tag: @tag)

    if task_tag
      task_tag.destroy
      head :no_content
    else
      render json: { errors: [ "Tag is not assigned to task" ] }, status: :not_found
    end
  end

  private

  def set_task
    @task = Task.find(params[:task_id])
  end

  def set_tag
    @tag = Tag.find(params[:tag_id])
  end
end
