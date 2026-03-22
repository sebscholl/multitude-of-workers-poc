class ChangeWorkerVersionNotNullOnErrorReports < ActiveRecord::Migration[8.0]
  def change
    WorkerErrorReport.where(worker_version_id: nil).delete_all
    change_column_null :worker_error_reports, :worker_version_id, false
  end
end
