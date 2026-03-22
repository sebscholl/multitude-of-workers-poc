class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  before_action :set_request_id

  rescue_from ActiveRecord::RecordInvalid do |e|
    @user = e.record
    render :new, status: :unprocessable_entity
  end

  rescue_from BaseWorker::TerminalWorkerError do |e|
    flash[:alert] = "Worker error: #{e.message}"
    redirect_back fallback_location: root_path
  end

  private

  def set_request_id
    Thread.current[:request_id] = request.request_id
  end
end
