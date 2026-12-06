class AnalyticsPolicy < ApplicationPolicy
  def index?
    user&.staff? || false
  end

  def export?
    user&.staff? || false
  end
end
