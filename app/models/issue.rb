require "csv"

class Issue < ApplicationRecord
  include PgSearch::Model

  STATUSES = %w[open in_progress resolved closed].freeze
  PRIORITIES = %w[low medium high critical].freeze
  CATEGORIES = %w[maintenance it cleaning security safety other].freeze
  ALLOWED_PHOTO_TYPES = %w[image/png image/jpeg image/webp].freeze
  MAX_PHOTO_SIZE = 5.megabytes
  MAX_PHOTO_COUNT = 5

  belongs_to :building
  belongs_to :reporter, class_name: "User", inverse_of: :reported_issues
  belongs_to :assignee, class_name: "User", optional: true, inverse_of: :assigned_issues

  has_many :comments, dependent: :destroy
  has_many :issue_upvotes, dependent: :destroy
  has_many :upvoters, through: :issue_upvotes, source: :user
  has_many_attached :photos

  pg_search_scope :search_full_text,
                  against: { title: "A", location: "A", description: "B" },
                  associated_against: { building: %i[name code], reporter: %i[name] },
                  using: {
                    tsearch: { prefix: true, dictionary: "english", any_word: true },
                    trigram: { threshold: 0.3, word_similarity: true }
                  }

  validates :title, presence: true, length: { minimum: 4, maximum: 160 }
  validates :description, presence: true, length: { minimum: 10, maximum: 5000 }
  validates :location, presence: true, length: { maximum: 120 }
  validates :status, inclusion: { in: STATUSES }
  validates :priority, inclusion: { in: PRIORITIES }
  validates :category, inclusion: { in: CATEGORIES }
  validates :latitude, numericality: { greater_than_or_equal_to: -90, less_than_or_equal_to: 90 }, allow_nil: true
  validates :longitude, numericality: { greater_than_or_equal_to: -180, less_than_or_equal_to: 180 }, allow_nil: true
  validate :validate_photos

  before_validation :set_default_coordinates
  before_save :sync_resolved_at

  scope :open_issues, -> { where(status: "open") }
  scope :in_progress, -> { where(status: "in_progress") }
  scope :resolved, -> { where(status: "resolved") }
  scope :closed_issues, -> { where(status: "closed") }
  scope :active, -> { where(status: %w[open in_progress]) }
  scope :publicly_visible, -> { where(public_visibility: true) }
  scope :unassigned, -> { where(assignee_id: nil) }
  scope :urgent, -> { where(priority: %w[critical high]) }
  scope :by_status, ->(status) { where(status: status) if status.present? }
  scope :by_category, ->(category) { where(category: category) if category.present? }
  scope :by_building, ->(building_id) { where(building_id: building_id) if building_id.present? }
  scope :by_priority, ->(priority) { where(priority: priority) if priority.present? }
  scope :by_location, ->(loc) { where("issues.location ILIKE ?", "%#{sanitize_sql_like(loc)}%") if loc.present? }
  scope :assigned_to, ->(user_id) { where(assignee_id: user_id) if user_id.present? }
  scope :reported_by, ->(user_id) { where(reporter_id: user_id) if user_id.present? }

  scope :search_text, lambda { |query|
    return all if query.blank?

    cleaned = query.to_s.strip
    if cleaned.length < 3
      term = "%#{sanitize_sql_like(cleaned)}%"
      where("issues.title ILIKE :q OR issues.location ILIKE :q OR issues.description ILIKE :q", q: term)
    else
      search_full_text(cleaned)
    end
  }

  scope :sorted_by, lambda { |sort_key|
    case sort_key
    when "most_upvoted"
      order(upvotes_count: :desc, created_at: :desc)
    when "oldest"
      order(created_at: :asc)
    when "priority"
      order(
        Arel.sql(
          "CASE priority WHEN 'critical' THEN 0 WHEN 'high' THEN 1 " \
          "WHEN 'medium' THEN 2 ELSE 3 END, created_at DESC"
        )
      )
    else
      order(created_at: :desc)
    end
  }

  scope :filter_and_search, lambda { |params|
    search_text(params[:q])
      .by_status(params[:status])
      .by_category(params[:category])
      .by_building(params[:building_id])
      .by_priority(params[:priority])
      .by_location(params[:location])
  }

  def resolution_hours
    return nil unless resolved_at

    ((resolved_at - created_at) / 1.hour).round(1)
  end

  def upvoted_by?(user)
    return false unless user

    issue_upvotes.exists?(user_id: user.id)
  end

  def self.average_resolution_hours(collection = all)
    resolved_records = collection.where.not(resolved_at: nil)
    return 0.0 unless resolved_records.exists?

    avg_seconds = resolved_records.average(Arel.sql("EXTRACT(EPOCH FROM (resolved_at - created_at))"))
    (avg_seconds.to_f / 3600.0).round(1)
  end

  def self.to_csv(collection)
    headers = %w[ID Title Category Priority Status Building Location Reporter Assignee Upvotes CreatedAt ResolvedAt]

    CSV.generate(headers: true) do |csv|
      csv << headers
      collection.find_each do |issue|
        csv << [
          issue.id,
          csv_safe(issue.title),
          issue.category,
          issue.priority,
          issue.status,
          csv_safe(issue.building.display_name),
          csv_safe(issue.location),
          csv_safe(issue.reporter.name),
          csv_safe(issue.assignee&.name || "Unassigned"),
          issue.upvotes_count,
          issue.created_at.iso8601,
          issue.resolved_at&.iso8601
        ]
      end
    end
  end

  def self.csv_safe(value)
    str = value.to_s
    str.match?(/\A[=+\-@]/) ? "'#{str}" : str
  end
  private_class_method :csv_safe

  private

  def set_default_coordinates
    return unless building

    self.latitude = building.latitude if latitude.blank?
    self.longitude = building.longitude if longitude.blank?
  end

  def sync_resolved_at
    if status.in?(%w[resolved closed])
      self.resolved_at ||= Time.current
    else
      self.resolved_at = nil
    end
  end

  def validate_photos
    return unless photos.attached?

    errors.add(:photos, "cannot exceed #{MAX_PHOTO_COUNT} images per issue") if photos.size > MAX_PHOTO_COUNT

    photos.each do |photo|
      unless ALLOWED_PHOTO_TYPES.include?(photo.blob.content_type)
        errors.add(:photos, "must be PNG, JPEG, or WebP images")
      end
      errors.add(:photos, "must each be smaller than 5 MB") if photo.blob.byte_size > MAX_PHOTO_SIZE
    end
  end
end
