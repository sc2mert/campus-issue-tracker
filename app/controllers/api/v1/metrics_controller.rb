module Api
  module V1
    class MetricsController < BaseController
      def index
        issues = Issue.publicly_visible
        render json: {
          generated_at: Time.current.iso8601,
          summary: summary_payload(issues),
          by_status: issues.group(:status).count,
          by_category: issues.group(:category).count,
          by_priority: issues.group(:priority).count
        }
      end

      private

      def summary_payload(issues)
        total = issues.count
        resolved = issues.where(status: %w[resolved closed]).count

        {
          total_issues: total,
          open_issues: issues.open_issues.count,
          in_progress_issues: issues.in_progress.count,
          resolved_issues: resolved,
          resolution_rate_percent: total.positive? ? ((resolved.to_f / total) * 100).round(1) : 0.0,
          average_resolution_hours: Issue.average_resolution_hours(issues)
        }
      end
    end
  end
end
