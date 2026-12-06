class CreateIssues < ActiveRecord::Migration[8.1]
  def change
    create_table :issues do |t|
      t.string :title, null: false
      t.text :description, null: false
      t.string :location, null: false
      t.string :status, null: false, default: "open"
      t.string :priority, null: false, default: "medium"
      t.string :category, null: false, default: "maintenance"
      t.references :building, null: false, foreign_key: true
      t.references :reporter, null: false, foreign_key: { to_table: :users }
      t.references :assignee, foreign_key: { to_table: :users }
      t.decimal :latitude, precision: 10, scale: 6
      t.decimal :longitude, precision: 10, scale: 6
      t.date :scheduled_for
      t.datetime :resolved_at
      t.integer :upvotes_count, null: false, default: 0
      t.boolean :public_visibility, null: false, default: true

      t.timestamps
    end

    add_index :issues, :status
    add_index :issues, :category
    add_index :issues, :priority
    add_index :issues, :created_at
    add_index :issues, :public_visibility
  end
end
