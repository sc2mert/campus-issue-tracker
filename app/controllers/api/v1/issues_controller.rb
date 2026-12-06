module Api
  module V1
    class IssuesController < BaseController
      def index
        issues = Issue.publicly_visible
                      .filter_and_search(search_params)
                      .includes(:building, :reporter)
                      .sorted_by(params[:sort])
                      .page(params[:page])
                      .per(per_page)

        render json: {
          meta: {
            current_page: issues.current_page,
            total_pages: issues.total_pages,
            total_count: issues.total_count
          },
          issues: issues.map { |issue| serialize_issue(issue) }
        }
      end

      def show
        issue = Issue.publicly_visible.includes(:building, :reporter, :assignee).find(params[:id])
        render json: { issue: serialize_issue(issue, include_details: true) }
      end

      private

      def search_params
        params.permit(:q, :status, :category, :building_id, :priority, :location)
      end

      def per_page
        requested = params[:per_page].to_i
        requested.between?(1, 100) ? requested : 20
      end

      def serialize_issue(issue, include_details: false)
        payload = base_issue_payload(issue)
        return payload unless include_details

        payload.merge(
          description: issue.description,
          reporter: issue.reporter.name,
          assignee: issue.assignee&.name,
          scheduled_for: issue.scheduled_for&.iso8601
        )
      end

      def base_issue_payload(issue)
        {
          id: issue.id,
          title: issue.title,
          category: issue.category,
          priority: issue.priority,
          status: issue.status,
          location: issue.location,
          latitude: issue.latitude&.to_f,
          longitude: issue.longitude&.to_f,
          upvotes_count: issue.upvotes_count,
          building: { id: issue.building.id, code: issue.building.code, name: issue.building.name },
          created_at: issue.created_at.iso8601,
          resolved_at: issue.resolved_at&.iso8601
        }
      end
    end
  end
end
