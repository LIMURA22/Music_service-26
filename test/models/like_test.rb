require "test_helper"

class LikeTest < ActiveSupport::TestCase
  test "like on post increments likes_count" do
    post = posts(:reaper_track)
    assert_difference -> { post.reload.likes_count }, 1 do
      Like.create!(user: users(:anya), likeable: post)
    end
  end

  test "like on comment increments comment likes_count" do
    comment = comments(:root_comment)
    assert_difference -> { comment.reload.likes_count }, 1 do
      Like.create!(user: users(:anya), likeable: comment)
    end
  end

  test "user can like the same thing only once" do
    duplicate = Like.new(user: users(:admin), likeable: posts(:guitar_basics))
    assert_not duplicate.valid?
  end

  test "only posts and comments are likeable" do
    like = Like.new(user: users(:admin), likeable: tags(:reaper))
    assert_not like.valid?
    assert like.errors.key?(:likeable_type)
  end

  test "destroying like decrements counter" do
    post = posts(:guitar_basics)
    assert_difference -> { post.reload.likes_count }, -1 do
      likes(:admin_likes_guitar).destroy
    end
  end
end
