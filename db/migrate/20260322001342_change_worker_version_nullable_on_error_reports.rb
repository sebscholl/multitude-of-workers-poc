class ChangeWorkerVersionNullableOnErrorReports < ActiveRecord::Migration[8.0]
  def change
    change_column_null :worker_error_reports, :worker_version_id, true
  end
end
