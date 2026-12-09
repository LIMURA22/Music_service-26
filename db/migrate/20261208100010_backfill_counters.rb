class BackfillCounters < ActiveRecord::Migration[8.1]
  def up
    execute <<~SQL
      UPDATE posts SET
        comments_count = (SELECT COUNT(*) FROM comments
                          WHERE comments.post_id = posts.id AND comments.deleted_at IS NULL),
        likes_count = (SELECT COUNT(*) FROM likes
                       WHERE likes.likeable_type = 'Post' AND likes.likeable_id = posts.id)
    SQL
  end

  def down
  end
end
