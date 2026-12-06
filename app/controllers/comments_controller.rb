class CommentsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_issue

  def create
    @comment = @issue.comments.build(comment_params)
    @comment.user = current_user
    authorize @comment

    if @comment.save
      redirect_to @issue, notice: "Comment posted."
    else
      redirect_to @issue, alert: @comment.errors.full_messages.to_sentence
    end
  end

  def destroy
    @comment = @issue.comments.find(params[:id])
    authorize @comment
    @comment.destroy
    redirect_to @issue, notice: "Comment removed.", status: :see_other
  end

  private

  def set_issue
    @issue = Issue.find(params[:issue_id])
  end

  def comment_params
    permitted = %i[body]
    permitted << :internal if current_user.staff?
    params.require(:comment).permit(permitted)
  end
end
