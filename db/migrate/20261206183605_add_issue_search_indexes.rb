class AddIssueSearchIndexes < ActiveRecord::Migration[8.1]
  def up
    enable_extension "pg_trgm" unless extension_enabled?("pg_trgm")

    execute <<~SQL.squish
      CREATE INDEX issues_search_idx ON issues
      USING gin(
        to_tsvector(
          'english',
          coalesce(title, '') || ' ' || coalesce(location, '') || ' ' || coalesce(description, '')
        )
      );
    SQL

    execute <<~SQL.squish
      CREATE INDEX issues_title_trgm_idx ON issues
      USING gin(title gin_trgm_ops);
    SQL
  end

  def down
    execute "DROP INDEX IF EXISTS issues_search_idx"
    execute "DROP INDEX IF EXISTS issues_title_trgm_idx"
  end
end
