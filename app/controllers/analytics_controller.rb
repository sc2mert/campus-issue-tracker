class AnalyticsController < ApplicationController
  before_action :authenticate_user!

  def index
    authorize :analytics, :index?
    issues = policy_scope(Issue)

    @total_issues = issues.count
    @open_issues = issues.open_issues.count
    @in_progress_issues = issues.in_progress.count
    @resolved_issues = issues.where(status: %w[resolved closed]).count
    @resolution_rate = @total_issues.positive? ? ((@resolved_issues.to_f / @total_issues) * 100).round(1) : 0.0

    resolved_records = issues.where.not(resolved_at: nil)
    @avg_resolution_hours = if resolved_records.exists?
                              avg_seconds = resolved_records.average(Arel.sql("EXTRACT(EPOCH FROM (resolved_at - created_at))"))
                              (avg_seconds.to_f / 3600.0).round(1)
                            else
                              0.0
                            end

    @by_status = issues.group(:status).count
    @by_category = issues.group(:category).count
    @by_priority = issues.group(:priority).count
    @by_building = Building.left_joins(:issues)
                           .group("buildings.id", "buildings.code", "buildings.name")
                           .order(Arel.sql("COUNT(issues.id) DESC"))
                           .pluck("buildings.code", "buildings.name", Arel.sql("COUNT(issues.id)"))

    @by_assignee = User.staff_members
                       .left_joins(:assigned_issues)
                       .group("users.id", "users.name", "users.role")
                       .order(Arel.sql("COUNT(issues.id) DESC"))
                       .pluck("users.name", "users.role", Arel.sql("COUNT(issues.id)"))
  end

  def export
    authorize :analytics, :export?
    issues = policy_scope(Issue).includes(:building, :reporter, :assignee).order(created_at: :desc)

    send_data Issue.to_csv(issues),
              filename: "sigq-maintenance-analytics-#{Date.current.iso8601}.csv",
              type: "text/csv; charset=utf-8"
  end
end
