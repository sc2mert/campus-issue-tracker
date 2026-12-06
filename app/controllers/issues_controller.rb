class IssuesController < ApplicationController
  before_action :authenticate_user!, except: %i[index map show]
  before_action :set_issue, only: %i[show edit update destroy update_status assign]
  before_action :load_form_collections, only: %i[new create edit update]

  def index
    base_scope = policy_scope(Issue)
    @status_counts = base_scope.group(:status).count
    @buildings = Building.ordered

    @issues = base_scope
              .filter_and_search(search_params)
              .sorted_by(params[:sort])
              .includes(:building, :reporter, :assignee)
              .page(params[:page])
              .per(12)
  end

  def map
    authorize Issue, :map?
    @buildings = Building.ordered
    @issues = policy_scope(Issue)
              .filter_and_search(search_params)
              .includes(:building, :reporter, :assignee)
              .where.not(latitude: nil, longitude: nil)
              .order(created_at: :desc)
  end

  def triage
    authorize Issue, :triage?
    @buildings = Building.ordered
    @staff_members = User.staff_members

    base_scope = policy_scope(Issue)
    @unassigned_issues = base_scope.active.unassigned.includes(:building, :reporter).sorted_by("priority")
    @urgent_issues = base_scope.active.urgent.includes(:building, :reporter, :assignee).sorted_by("priority")
    @active_issues = base_scope
                     .active
                     .filter_and_search(search_params)
                     .includes(:building, :reporter, :assignee)
                     .sorted_by(params[:sort].presence || "priority")
                     .page(params[:page])
                     .per(15)
  end

  def show
    authorize @issue
    @comments = policy_scope(@issue.comments).includes(:user).chronological
    @comment = @issue.comments.build
    @staff_members = User.staff_members if current_user&.can_triage?
  end

  def new
    @issue = current_user.reported_issues.build(public_visibility: true)
    authorize @issue
  end

  def create
    @issue = current_user.reported_issues.build
    authorize @issue
    @issue.assign_attributes(permitted_attributes(@issue))

    if @issue.save
      redirect_to @issue, notice: "Campus issue reported successfully."
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
    authorize @issue
  end

  def update
    authorize @issue

    if @issue.update(permitted_attributes(@issue))
      redirect_to @issue, notice: "Issue updated successfully."
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    authorize @issue
    @issue.destroy
    redirect_to issues_path, notice: "Issue deleted successfully.", status: :see_other
  end

  def update_status
    authorize @issue, :update_status?

    if @issue.update(params.require(:issue).permit(:status))
      redirect_back fallback_location: @issue, notice: "Issue status updated to #{@issue.status.humanize}."
    else
      redirect_back fallback_location: @issue, alert: @issue.errors.full_messages.to_sentence
    end
  end

  def assign
    authorize @issue, :assign?
    permitted = params.require(:issue).permit(:assignee_id, :priority, :scheduled_for)

    if @issue.update(permitted)
      redirect_back fallback_location: @issue, notice: "Issue assignment and priority updated."
    else
      redirect_back fallback_location: @issue, alert: @issue.errors.full_messages.to_sentence
    end
  end

  def export
    authorize Issue, :export?
    issues = policy_scope(Issue)
             .filter_and_search(search_params)
             .includes(:building, :reporter, :assignee)
             .order(created_at: :desc)

    send_data Issue.to_csv(issues),
              filename: "campus-issues-#{Date.current.iso8601}.csv",
              type: "text/csv; charset=utf-8"
  end

  private

  def set_issue
    @issue = Issue.find(params[:id])
  end

  def load_form_collections
    @buildings = Building.ordered
    @staff_members = User.staff_members if current_user&.staff?
  end

  def search_params
    params.permit(:q, :status, :category, :building_id, :priority, :location)
  end
end
