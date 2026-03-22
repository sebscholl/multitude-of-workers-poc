class CreateWorkerErrorReports < ActiveRecord::Migration[8.0]
  def change
    create_table :worker_error_reports do |t|
      t.references :worker_record, null: false, foreign_key: true
      t.references :worker_version, null: false, foreign_key: true
      t.string :request_id
      t.string :error_class
      t.text :error_message
      t.text :error_backtrace
      t.text :input_data

      t.timestamps
    end
  end
end
