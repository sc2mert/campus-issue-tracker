class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :trackable,
         :omniauthable, omniauth_providers: %i[entra_id]

  enum :role, { member: 0, maintenance: 1, dispatcher: 2, admin: 3 }

  has_many :reported_issues, class_name: "Issue", foreign_key: :reporter_id,
                             dependent: :restrict_with_error, inverse_of: :reporter
  has_many :assigned_issues, class_name: "Issue", foreign_key: :assignee_id,
                             dependent: :nullify, inverse_of: :assignee
  has_many :comments, dependent: :destroy
  has_many :issue_upvotes, dependent: :destroy
  has_many :upvoted_issues, through: :issue_upvotes, source: :issue

  validates :name, presence: true, length: { maximum: 100 }
  validates :department, length: { maximum: 100 }, allow_blank: true
  validate :email_must_be_ipt_domain, if: -> { provider == "entra_id" }

  scope :staff_members, -> { where(role: %i[maintenance dispatcher admin]).order(:name) }

  def self.from_omniauth(auth)
    where(provider: auth.provider, uid: auth.uid).first_or_create do |user|
      user.email = auth.info.email
      user.password = Devise.friendly_token[0, 20]
      user.name = auth.info.name.presence || auth.info.email.to_s.split("@").first
    end
  end

  def password_required?
    super && provider.blank?
  end

  def staff?
    maintenance? || dispatcher? || admin?
  end

  def can_triage?
    dispatcher? || admin?
  end

  def display_role
    case role
    when "member" then "Campus Member"
    when "maintenance" then "Maintenance Staff"
    when "dispatcher" then "Dispatcher"
    when "admin" then "Administrator"
    else role.to_s.humanize
    end
  end

  private

  def email_must_be_ipt_domain
    return if email&.downcase&.ends_with?("@ipt.pt")

    errors.add(:email, "must be an @ipt.pt address")
  end
end
