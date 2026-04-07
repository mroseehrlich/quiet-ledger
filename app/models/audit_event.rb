class AuditEvent < ApplicationRecord
  EVENT_TYPES = %w[
    account_viewed
    permissions_changed
    record_updated
    export_generated
    sensitive_field_accessed
  ].freeze

  before_validation :normalize_event_type

  validates :event_type, presence: true, inclusion: { in: EVENT_TYPES }
  validates :actor_type, :actor_id, :target_type, :target_id, :occurred_at, :metadata, presence: true
  validate :metadata_is_a_hash

  scope :recent_first, -> { order(occurred_at: :desc, id: :desc) }
  scope :with_event_type, ->(event_type) { where(event_type: event_type) }
  scope :sensitive_only, -> { where(contains_sensitive_context: true) }
  scope :between, lambda { |from, to|
    scope = all
    scope = scope.where("occurred_at >= ?", from) if from.present?
    scope = scope.where("occurred_at <= ?", to) if to.present?
    scope
  }

  def redacted?
    redacted_at.present?
  end

  private

  def normalize_event_type
    self.event_type = event_type.to_s.downcase.strip
  end

  def metadata_is_a_hash
    errors.add(:metadata, "must be a hash") unless metadata.is_a?(Hash)
  end

end
