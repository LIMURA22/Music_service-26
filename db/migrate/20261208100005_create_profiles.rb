class CreateProfiles < ActiveRecord::Migration[8.1]
  def change
    create_table :profiles do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      t.string :bio
      t.text   :description
      t.string :city
      t.text   :links
      t.string :experience_level
      t.string :instrument
      t.string :role_tags

      t.timestamps
    end

    reversible do |dir|
      dir.up do
        execute <<~SQL
          INSERT INTO profiles (user_id, created_at, updated_at)
          SELECT id, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP FROM users
        SQL
      end
    end
  end
end
