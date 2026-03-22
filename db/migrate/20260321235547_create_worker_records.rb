class CreateWorkerRecords < ActiveRecord::Migration[8.0]
  def change
    create_table :worker_records do |t|
      t.string :worker_class_name
      t.integer :current_version_id
      t.integer :successful_calls_count, default: 0
      t.integer :error_count, default: 0

      t.timestamps
    end
    add_index :worker_records, :worker_class_name, unique: true
  end
end
