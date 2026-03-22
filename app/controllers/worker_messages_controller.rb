class WorkerMessagesController < ApplicationController
  before_action :set_worker_record

  # POST /workers/:worker_id/messages
  def create
    if params[:content].blank?
      redirect_to worker_path(@worker_record), alert: "Message cannot be blank."
      return
    end
    @worker_record.messages.create!(content: params[:content], status: "pending")
    redirect_to worker_path(@worker_record), notice: "Message sent to worker inbox."
  end

  # POST /workers/:worker_id/process_inbox
  def process_inbox
    worker_class = @worker_record.worker_class_name.camelize.constantize
    worker_class.process_inbox!
    redirect_to worker_path(@worker_record), notice: "Inbox processed."
  rescue StandardError => e
    redirect_to worker_path(@worker_record), alert: "Error processing inbox: #{e.message}"
  end

  private

  def set_worker_record
    @worker_record = WorkerRecord.find(params[:worker_id] || params[:id])
  end
end
