class AuditEventRedactor
  def initialize(audit_event:, fields: nil)
    @audit_event = audit_event
    @fields = Array(fields).map(&:to_s)
  end

  def call
    return @audit_event if @audit_event.redacted? && @fields.empty?

    new_metadata =
      if @fields.empty?
        {}
      else
        @audit_event.metadata.except(*@fields)
      end

    @audit_event.update!(
      metadata: new_metadata,
      redacted_at: Time.current
    )

    @audit_event
  end
end