module Api    
  module V1  
    class AuditEventsController < ApplicationController

      before_action :set_audit_event, only: [:show, :redact]

      def index
        audit_events = AuditEvent.all
        audit_events = audit_events.with_event_type(params[:event_type]) if params[:event_type].present?
        audit_events = audit_events.where(actor_id: params[:actor_id]) if params[:actor_id].present?
        audit_events = audit_events.where(actor_type: params[:actor_type]) if params[:actor_type].present?
        audit_events = audit_events.where(target_id: params[:target_id]) if params[:target_id].present?
        audit_events = audit_events.where(target_type: params[:target_type]) if params[:target_type].present?
        audit_events = audit_events.sensitive_only if truthy_param?(params[:contains_sensitive_context])

        if params[:from].present? || params[:to].present?
          from = parse_time(params[:from])
          to = parse_time(params[:to])
          audit_events = audit_events.between(from, to)
        end

        render json: audit_events.recent_first.limit(limit_param)
      end

      def show
        render json: @audit_event
      end

      def create
        audit_event = AuditEvent.new(audit_event_params)
        audit_event.occurred_at ||= Time.current
        audit_event.save!
        render json: audit_event, status: :created
      end

      def redact
        redacted_event = AuditEventRedactor.new(
          audit_event: @audit_event,
          fields: params[:fields]
        ).call

        render json: redacted_event
      end

      private

      def set_audit_event
        @audit_event = AuditEvent.find(params[:id])
      end

      def audit_event_params
        params.require(:audit_event).permit(
          :event_type,
          :actor_type,
          :actor_id,
          :actor_role,
          :target_type,
          :target_id,
          :request_id,
          :ip_address_masked,
          :contains_sensitive_context,
          :legal_hold,
          :occurred_at,
          metadata: {}
        )
      end

      def occurred_at_param
        parse_time(params.dig(:audit_event, :occurred_at)) || Time.current
      end

      def parse_time(value)
        return nil if value.blank?
        Time.zone.parse(value)
      rescue ArgumentError, TypeError
        nil
      end

      def truthy_param?(value)
        ActiveModel::Type::Boolean.new.cast(value)
      end

      def limit_param
        requested = params[:limit].to_i
        return 100 if requested <= 0
        [requested, 500].min
      end
    end
  end
end
