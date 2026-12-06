class IssueUpvote < ApplicationRecord
  belongs_to :issue, counter_cache: :upvotes_count
  belongs_to :user

  validates :user_id, uniqueness: { scope: :issue_id, message: "has already upvoted this issue" }
end
