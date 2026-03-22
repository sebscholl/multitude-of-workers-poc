class CreateWorkerMessages < ActiveRecord::Migration[8.0]
  def change
    create_table :worker_messages do |t|
      t.references :worker_record, null: false, foreign_key: true
      t.text :content
      t.string :status, default: "pending"
      t.datetime :processed_at

      t.timestamps
    end
  end
end
