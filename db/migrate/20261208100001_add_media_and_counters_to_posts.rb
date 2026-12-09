class AddMediaAndCountersToPosts < ActiveRecord::Migration[8.1]
  def change
    change_table :posts, bulk: true do |t|
      t.string  :post_type, null: false, default: "article"
      t.string  :audio_file
      t.string  :video_url
      t.integer :views_count, null: false, default: 0
      t.integer :comments_count, null: false, default: 0
      t.integer :likes_count, null: false, default: 0
    end

    add_index :posts, :post_type
    add_index :posts, :status
  end
end
