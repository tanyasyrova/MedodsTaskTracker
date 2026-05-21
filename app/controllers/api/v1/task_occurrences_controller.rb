class Api::V1::TaskOccurrencesController < ApplicationController
  before_action :set_occurrence

  def start
    transition(:start!)
  end

  def complete
    transition(:complete!)
  end

  def cancel
    transition(:cancel!)
  end

  def reopen
    transition(:reopen!)
  end

  private

  def set_occurrence
    @occurrence = TaskOccurrence.find(params[:id])
  end

  def transition(event)
    if @occurrence.send(event)
      render json: @occurrence
    else
      render json: {
        errors: @occurrence.errors.full_messages
      }, status: :unprocessable_entity
    end
  end
end
