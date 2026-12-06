class Building < ApplicationRecord
  has_many :issues, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: { case_sensitive: false }, length: { maximum: 120 }
  validates :code, presence: true, uniqueness: { case_sensitive: false }, length: { maximum: 20 }
  validates :latitude, presence: true,
                       numericality: { greater_than_or_equal_to: -90, less_than_or_equal_to: 90 }
  validates :longitude, presence: true,
                        numericality: { greater_than_or_equal_to: -180, less_than_or_equal_to: 180 }

  before_validation :normalize_code

  scope :ordered, -> { order(:code, :name) }

  def display_name
    "#{code} - #{name}"
  end

  def open_issues_count
    issues.active.count
  end

  private

  def normalize_code
    self.code = code.to_s.strip.upcase if code.present?
  end
end
