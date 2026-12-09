require "test_helper"

class CommentTest < ActiveSupport::TestCase
  test "requires body" do
    comment = Comment.new(post: posts(:guitar_basics), body: "")
    assert_not comment.valid?
  end

  test "creating a comment increments post comments_count" do
    post = posts(:reaper_track)
    assert_difference -> { post.reload.comments_count }, 1 do
      post.comments.create!(body: "Хорошо звучит", user: users(:anya))
    end
  end

  test "soft delete and restore keep comments_count in sync" do
    comment = comments(:root_comment)
    post = comment.post

    assert_difference -> { post.reload.comments_count }, -1 do
      comment.update!(deleted_at: Time.current)
    end
    assert_difference -> { post.reload.comments_count }, 1 do
      comment.update!(deleted_at: nil)
    end
  end

  test "replies are linked through parent" do
    assert_equal comments(:root_comment), comments(:reply).parent
    assert_includes comments(:root_comment).replies, comments(:reply)
  end

  test "roots scope excludes replies" do
    assert_includes Comment.roots, comments(:root_comment)
    assert_not_includes Comment.roots, comments(:reply)
  end

  test "reply must belong to the same post" do
    reply = Comment.new(post: posts(:reaper_track), parent: comments(:root_comment), body: "Ответ")
    assert_not reply.valid?
    assert reply.errors.key?(:parent)
  end

  test "deleted replies are hidden" do
    comments(:reply).update!(deleted_at: Time.current)
    assert_empty comments(:root_comment).replies.reload
  end
end
