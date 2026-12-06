class CommentPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      if user&.staff?
        scope.all
      else
        scope.public_notes
      end
    end
  end

  def create?
    return false unless user
    return user.staff? if record.internal?

    IssuePolicy.new(user, record.issue).show?
  end

  def destroy?
    return false unless user

    user.admin? || record.user_id == user.id
  end
end
