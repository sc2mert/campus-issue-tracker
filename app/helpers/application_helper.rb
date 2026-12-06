module ApplicationHelper
  def nav_link_class(path)
    base = "nav-link px-3"
    current_page?(path) ? "#{base} active fw-semibold" : base
  end

  def role_badge_class(role)
    case role.to_s
    when "admin" then "bg-danger-subtle text-danger-emphasis border border-danger-subtle"
    when "dispatcher" then "bg-primary-subtle text-primary-emphasis border border-primary-subtle"
    when "maintenance" then "bg-warning-subtle text-warning-emphasis border border-warning-subtle"
    else "bg-secondary-subtle text-secondary-emphasis border border-secondary-subtle"
    end
  end
end
