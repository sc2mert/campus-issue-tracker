module IssuesHelper
  def status_badge_class(status)
    case status.to_s
    when "open" then "bg-danger-subtle text-danger-emphasis border border-danger-subtle"
    when "in_progress" then "bg-warning-subtle text-warning-emphasis border border-warning-subtle"
    when "resolved" then "bg-success-subtle text-success-emphasis border border-success-subtle"
    when "closed" then "bg-secondary-subtle text-secondary-emphasis border border-secondary-subtle"
    else "bg-light text-dark border"
    end
  end

  def status_label(status)
    status.to_s.tr("_", " ").titleize
  end

  def priority_badge_class(priority)
    case priority.to_s
    when "critical" then "bg-danger text-white"
    when "high" then "bg-warning text-dark"
    when "medium" then "bg-info-subtle text-info-emphasis border border-info-subtle"
    when "low" then "bg-light text-secondary border"
    else "bg-light text-dark border"
    end
  end

  def category_icon(category)
    case category.to_s
    when "maintenance" then "bi-tools"
    when "it" then "bi-pc-display"
    when "cleaning" then "bi-droplet"
    when "security" then "bi-shield-check"
    when "safety" then "bi-exclamation-triangle"
    else "bi-clipboard-check"
    end
  end

  def category_label(category)
    category == "it" ? "IT & Network" : category.to_s.titleize
  end

  def status_color_hex(status)
    case status.to_s
    when "open" then "#dc3545"
    when "in_progress" then "#f59e0b"
    when "resolved" then "#198754"
    else "#6c757d"
    end
  end

  def map_markers_json(issues)
    issues.filter_map do |issue|
      next if issue.latitude.blank? || issue.longitude.blank?

      {
        id: issue.id,
        title: issue.title,
        status: issue.status,
        status_label: status_label(issue.status),
        priority: issue.priority,
        category: category_label(issue.category),
        location: issue.location,
        building: issue.building.display_name,
        lat: issue.latitude.to_f,
        lng: issue.longitude.to_f,
        color: status_color_hex(issue.status),
        url: issue_path(issue)
      }
    end.to_json
  end
end
