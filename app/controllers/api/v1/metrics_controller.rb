module Api
  module V1
    class MetricsController < BaseController
      def index
        issues = Issue.publicly_visible
        total = issues.count
        resolved = issues.where(status: %w[resolved closed]).count
        resolved_records = issues.where.not(resolved_at: nil)

        avg_hours = if resolved_records.exists?
                      avg_seconds = resolved_records.average(Arel.sql("EXTRACT(EPOCH FROM (resolved_at - created_at))"))
                      (avg_seconds.to_f / 3600.0).round(1)
                    else
                      0.0
                    end

        render json: {
          generated_at: Time.current.iso8601,
          summary: {
            total_issues: total,
            open_issues: issues.open_issues.count,
            in_progress_issues: issues.in_progress.count,
            resolved_issues: resolved,
            resolution_rate_percent: total.positive? ? ((resolved.to_f / total) * 100).round(1) : 0.0,
            average_resolution_hours: avg_hours
          },
          by_status: issues.group(:status).count,
          by_category: issues.group(:category).count,
          by_priority: issues.group(:priority).count
        }
      end
    end
  end
end
