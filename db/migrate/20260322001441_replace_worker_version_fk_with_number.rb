class ReplaceWorkerVersionFkWithNumber < ActiveRecord::Migration[8.0]
  def change
    remove_reference :worker_error_reports, :worker_version, foreign_key: true
    add_column :worker_error_reports, :worker_version_number, :integer, default: 0
  end
end
