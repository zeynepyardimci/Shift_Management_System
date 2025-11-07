class ApplicationController < ActionController::Base
  # Disable strict browser checks to allow Cypress/Electron and headless browsers in tests
  # If you want to re-enable in production only, use:
  # allow_browser versions: :modern if Rails.env.production?
  protect_from_forgery unless: -> { request.format.json? }
end
