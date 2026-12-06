class Comment < ApplicationRecord
  belongs_to :issue
  belongs_to :user

  validates :body, presence: true, length: { minimum: 2, maximum: 2000 }
  validate :internal_notes_require_staff

  scope :public_notes, -> { where(internal: false) }
  scope :internal_notes, -> { where(internal: true) }
  scope :chronological, -> { order(created_at: :asc) }

  private

  def internal_notes_require_staff
    return unless internal?
    return if user&.staff?

    errors.add(:internal, "work notes can only be created by maintenance or administrative staff")
  end
end
