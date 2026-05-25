class ApplicationController < ActionController::API
  rescue_from ActiveRecord::RecordNotFound, with: :render_not_found
  rescue_from ActionController::ParameterMissing, with: :render_bad_request
  rescue_from ActionController::BadRequest, with: :render_bad_request
  rescue_from ActiveRecord::RecordInvalid, with: :render_unprocessable_entity
  rescue_from StateMachines::InvalidTransition, with: :render_invalid_transition

  private

  def render_not_found(exception)
    render json: { errors: [ exception.message ] }, status: :not_found
  end

  def render_bad_request(exception)
    render json: { errors: [ exception.message ] }, status: :bad_request
  end

  def render_unprocessable_entity(exception)
    render json: { errors: exception.record.errors.full_messages }, status: :unprocessable_entity
  end

  def render_invalid_transition(exception)
    render json: { errors: [ exception.message ] }, status: :unprocessable_entity
  end
end
