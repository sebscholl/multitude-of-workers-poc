class ReaddWorkerVersionToErrorReports < ActiveRecord::Migration[8.0]
  def change
    remove_column :worker_error_reports, :worker_version_number, :integer
    add_reference :worker_error_reports, :worker_version, null: true, foreign_key: true
  end
end
