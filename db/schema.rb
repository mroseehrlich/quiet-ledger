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

ActiveRecord::Schema[8.1].define(version: 2026_04_06_164000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "audit_events", force: :cascade do |t|
    t.bigint "actor_id", null: false
    t.string "actor_role"
    t.string "actor_type", null: false
    t.boolean "contains_sensitive_context", default: false, null: false
    t.datetime "created_at", null: false
    t.string "event_type", null: false
    t.string "ip_address_masked"
    t.boolean "legal_hold", default: false, null: false
    t.jsonb "metadata", default: {}, null: false
    t.datetime "occurred_at", null: false
    t.datetime "redacted_at"
    t.string "request_id"
    t.bigint "target_id", null: false
    t.string "target_type", null: false
    t.datetime "updated_at", null: false
    t.index ["actor_type", "actor_id"], name: "index_audit_events_on_actor_type_and_actor_id"
    t.index ["contains_sensitive_context"], name: "index_audit_events_on_contains_sensitive_context"
    t.index ["event_type"], name: "index_audit_events_on_event_type"
    t.index ["legal_hold"], name: "index_audit_events_on_legal_hold"
    t.index ["metadata"], name: "index_audit_events_on_metadata", using: :gin
    t.index ["occurred_at"], name: "index_audit_events_on_occurred_at"
    t.index ["request_id"], name: "index_audit_events_on_request_id"
    t.index ["target_type", "target_id"], name: "index_audit_events_on_target_type_and_target_id"
  end
end
