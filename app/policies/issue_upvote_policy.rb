class IssueUpvotePolicy < ApplicationPolicy
  def create?
    user.present? && IssuePolicy.new(user, record.issue).show?
  end

  def destroy?
    user.present? && record.user_id == user.id
  end
end
