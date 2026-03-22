# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2026_03_22_001745) do
  create_table "users", force: :cascade do |t|
    t.string "name"
    t.text "bio"
    t.text "description"
    t.date "birthday"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "worker_error_reports", force: :cascade do |t|
    t.integer "worker_record_id", null: false
    t.string "request_id"
    t.string "error_class"
    t.text "error_message"
    t.text "error_backtrace"
    t.text "input_data"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "worker_version_id", null: false
    t.index ["worker_record_id"], name: "index_worker_error_reports_on_worker_record_id"
    t.index ["worker_version_id"], name: "index_worker_error_reports_on_worker_version_id"
  end

  create_table "worker_messages", force: :cascade do |t|
    t.integer "worker_record_id", null: false
    t.text "content"
    t.string "status", default: "pending"
    t.datetime "processed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["worker_record_id"], name: "index_worker_messages_on_worker_record_id"
  end

  create_table "worker_records", force: :cascade do |t|
    t.string "worker_class_name"
    t.integer "current_version_id"
    t.integer "successful_calls_count", default: 0
    t.integer "error_count", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["worker_class_name"], name: "index_worker_records_on_worker_class_name", unique: true
  end

  create_table "worker_versions", force: :cascade do |t|
    t.integer "worker_record_id", null: false
    t.integer "version_number"
    t.text "code"
    t.string "checksum"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["worker_record_id", "version_number"], name: "index_worker_versions_on_worker_record_id_and_version_number", unique: true
    t.index ["worker_record_id"], name: "index_worker_versions_on_worker_record_id"
  end

  add_foreign_key "worker_error_reports", "worker_records"
  add_foreign_key "worker_error_reports", "worker_versions"
  add_foreign_key "worker_messages", "worker_records"
  add_foreign_key "worker_versions", "worker_records"
end
