class CreateCommunities < ActiveRecord::Migration[8.1]
  def change
    create_table :communities do |t|
      t.string :name, null: false
      t.text   :description
      t.string :cover_image
      t.references :owner, null: false, foreign_key: { to_table: :users }
      t.integer :members_count, null: false, default: 0

      t.timestamps
    end
    add_index :communities, :name, unique: true

    create_table :community_memberships do |t|
      t.references :user, null: false, foreign_key: true
      t.references :community, null: false, foreign_key: true
      t.string :role, null: false, default: "member"

      t.datetime :created_at, null: false
    end
    add_index :community_memberships, [ :user_id, :community_id ], unique: true

    add_reference :posts, :community, foreign_key: true, null: true
  end
end
