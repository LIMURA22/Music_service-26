require "test_helper"

class CommentsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @post = posts(:guitar_basics)
    sign_in users(:admin)
  end

  test "team member adds a comment" do
    assert_difference -> { @post.reload.comments_count }, 1 do
      post post_comments_url(@post), params: { comment: { body: "Супер!" } }
    end
    assert_redirected_to post_url(@post, anchor: "comment_#{Comment.order(:id).last.id}")
  end

  test "destroy soft-deletes comment" do
    comment = comments(:root_comment)
    delete post_comment_url(@post, comment)
    assert_redirected_to post_url(@post)
    assert comment.reload.deleted?
  end

  test "reply is attached to parent comment" do
    parent = comments(:root_comment)
    post post_comments_url(@post), params: { comment: { body: "Согласна", parent_id: parent.id } }
    assert_equal parent, Comment.order(:id).last.parent
  end
end
