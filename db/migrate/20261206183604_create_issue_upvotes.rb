class CreateIssueUpvotes < ActiveRecord::Migration[8.1]
  def change
    create_table :issue_upvotes do |t|
      t.references :issue, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end

    add_index :issue_upvotes, %i[user_id issue_id], unique: true
  end
end
