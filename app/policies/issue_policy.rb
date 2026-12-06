class IssuePolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      if user&.staff?
        scope.all
      elsif user
        scope.publicly_visible.or(scope.where(reporter_id: user.id))
      else
        scope.publicly_visible
      end
    end
  end

  def index?
    true
  end

  def map?
    true
  end

  def show?
    record.public_visibility? || owner? || staff?
  end

  def create?
    user.present?
  end

  def update?
    staff? || (owner? && record.status == "open")
  end

  def destroy?
    admin? || (owner? && record.status == "open")
  end

  def triage?
    staff?
  end

  def update_status?
    staff?
  end

  def assign?
    dispatcher_or_admin?
  end

  def export?
    staff?
  end

  def permitted_attributes
    if dispatcher_or_admin?
      [
        :title, :description, :location, :category, :building_id,
        :latitude, :longitude, :public_visibility, :status, :priority,
        :assignee_id, :scheduled_for, { photos: [] }
      ]
    elsif staff?
      [
        :title, :description, :location, :category, :building_id,
        :latitude, :longitude, :public_visibility, :status, :scheduled_for,
        { photos: [] }
      ]
    else
      [
        :title, :description, :location, :category, :building_id,
        :latitude, :longitude, :public_visibility, { photos: [] }
      ]
    end
  end

  private

  def owner?
    user.present? && record.reporter_id == user.id
  end

  def staff?
    user&.staff? || false
  end

  def dispatcher_or_admin?
    user&.can_triage? || false
  end

  def admin?
    user&.admin? || false
  end
end
