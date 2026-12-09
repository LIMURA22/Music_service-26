class MakeLikesPolymorphic < ActiveRecord::Migration[8.1]
  def up
    add_reference :likes, :likeable, polymorphic: true, null: true

    execute <<~SQL
      UPDATE likes SET likeable_type = 'Post', likeable_id = post_id
    SQL

    execute <<~SQL
      DELETE FROM likes WHERE id NOT IN (
        SELECT MIN(id) FROM likes GROUP BY user_id, likeable_type, likeable_id
      )
    SQL

    remove_reference :likes, :post, foreign_key: true, index: true
    change_column_null :likes, :likeable_type, false
    change_column_null :likes, :likeable_id, false
    add_index :likes, [ :user_id, :likeable_type, :likeable_id ], unique: true, name: "index_likes_uniqueness"
  end

  def down
    remove_index :likes, name: "index_likes_uniqueness"
    add_reference :likes, :post, foreign_key: true, null: true

    execute <<~SQL
      UPDATE likes SET post_id = likeable_id WHERE likeable_type = 'Post'
    SQL
    execute <<~SQL
      DELETE FROM likes WHERE post_id IS NULL
    SQL

    remove_reference :likes, :likeable, polymorphic: true
    change_column_null :likes, :post_id, false
  end
end
