class AddRepliesAndLikesCountToComments < ActiveRecord::Migration[8.1]
  def change
    add_reference :comments, :parent, foreign_key: { to_table: :comments }, null: true
    add_column :comments, :likes_count, :integer, null: false, default: 0
  end
end
