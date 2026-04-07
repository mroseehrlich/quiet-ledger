class CreateAuditEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :audit_events do |t|
      t.string :event_type, null: false
      t.string :actor_type, null: false
      t.bigint :actor_id, null: false
      t.string :actor_role
      t.string :target_type, null: false
      t.bigint :target_id, null: false
      t.datetime :occurred_at, null: false
      t.string :request_id
      t.string :ip_address_masked
      t.jsonb :metadata, null: false, default: {}
      t.boolean :contains_sensitive_context, null: false, default: false
      t.datetime :redacted_at
      t.boolean :legal_hold, null: false, default: false

      t.timestamps
    end

    add_index :audit_events, :event_type
    add_index :audit_events, [:actor_type, :actor_id]
    add_index :audit_events, [:target_type, :target_id]
    add_index :audit_events, :occurred_at
    add_index :audit_events, :contains_sensitive_context
    add_index :audit_events, :legal_hold
    add_index :audit_events, :request_id
    add_index :audit_events, :metadata, using: :gin
  end
end
