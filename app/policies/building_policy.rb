class BuildingPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.all
    end
  end

  def index?
    user&.admin? || false
  end

  def show?
    user&.admin? || false
  end

  def create?
    user&.admin? || false
  end

  def update?
    user&.admin? || false
  end

  def destroy?
    user&.admin? || false
  end
end
