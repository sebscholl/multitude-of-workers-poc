class CreateWorkerVersions < ActiveRecord::Migration[8.0]
  def change
    create_table :worker_versions do |t|
      t.references :worker_record, null: false, foreign_key: true
      t.integer :version_number
      t.text :code
      t.string :checksum

      t.timestamps
    end
    add_index :worker_versions, [:worker_record_id, :version_number], unique: true
  end
end
