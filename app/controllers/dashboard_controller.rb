class DashboardController < ApplicationController
  def index
    scoped_issues = policy_scope(Issue)

    @total_count = scoped_issues.count
    @open_count = scoped_issues.open_issues.count
    @in_progress_count = scoped_issues.in_progress.count
    @resolved_count = scoped_issues.where(status: %w[resolved closed]).count
    @urgent_count = scoped_issues.active.urgent.count

    @recent_issues = scoped_issues
                     .includes(:building, :reporter, :assignee)
                     .order(created_at: :desc)
                     .limit(6)

    @top_upvoted_issues = scoped_issues
                          .active
                          .includes(:building)
                          .order(upvotes_count: :desc, created_at: :desc)
                          .limit(5)

    @map_issues = scoped_issues
                  .active
                  .includes(:building)
                  .where.not(latitude: nil, longitude: nil)
                  .limit(50)

    @category_counts = scoped_issues.group(:category).count
    @buildings = Building.ordered
  end
end
