class UpvotesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_issue

  def create
    upvote = @issue.issue_upvotes.build(user: current_user)
    authorize upvote

    if upvote.save
      redirect_back fallback_location: @issue, notice: "Upvote recorded."
    else
      redirect_back fallback_location: @issue, alert: upvote.errors.full_messages.to_sentence
    end
  end

  def destroy
    upvote = @issue.issue_upvotes.find_by!(user: current_user)
    authorize upvote
    upvote.destroy
    redirect_back fallback_location: @issue, notice: "Upvote removed.", status: :see_other
  end

  private

  def set_issue
    @issue = Issue.find(params[:issue_id])
  end
end
