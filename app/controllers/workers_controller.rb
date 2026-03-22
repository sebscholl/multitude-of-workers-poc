class WorkersController < ApplicationController
  before_action :set_worker_record, only: [:show]

  # GET /workers
  def index
    @workers = WorkerRecord.all.includes(:current_version)
  end

  # GET /workers/1
  def show
    @versions = @worker_record.versions.order(version_number: :desc)
    @error_reports = @worker_record.error_reports.order(created_at: :desc).limit(20)
    @messages = @worker_record.messages.order(created_at: :desc).limit(20)
  end

  private

  def set_worker_record
    @worker_record = WorkerRecord.find(params[:id])
  end
end
