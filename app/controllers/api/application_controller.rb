module Api
  class ApplicationController < ActionController::Base
    # API controller base class
    protect_from_forgery with: :null_session
    respond_to :json

    rescue_from ActiveRecord::RecordNotFound, with: :record_not_found
    rescue_from ActiveRecord::RecordInvalid, with: :record_invalid
    rescue_from ActionController::ParameterMissing, with: :parameter_missing

    private

    def record_not_found(exception)
      render json: { error: 'Record not found', message: exception.message }, status: :not_found
    end

    def record_invalid(exception)
      render json: { error: 'Validation failed', messages: exception.record.errors.full_messages }, status: :unprocessable_entity
    end

    def parameter_missing(exception)
      render json: { error: 'Parameter missing', message: exception.message }, status: :bad_request
    end
  end
end


