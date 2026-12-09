require "test_helper"

class PostsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @post = posts(:guitar_basics)
  end

  test "guest is redirected to sign in" do
    get posts_url
    assert_redirected_to new_user_session_url
  end

  test "team member sees the feed" do
    sign_in users(:admin)
    get posts_url
    assert_response :success
  end

  test "regular user is redirected while site is in pre-launch" do
    sign_in users(:anya)
    get posts_url
    assert_redirected_to root_url
  end

  test "show counts a view of approved post" do
    sign_in users(:admin)
    assert_difference -> { @post.reload.views_count }, 1 do
      get post_url(@post)
    end
    assert_response :success
  end

  test "admin creates a video post that is published immediately" do
    sign_in users(:admin)
    assert_difference("Post.count") do
      post posts_url, params: { post: { title: "Видео-урок по аккордам", post_type: "video",
                                        video_url: "https://www.youtube.com/watch?v=abc" } }
    end
    created = Post.order(:id).last
    assert_redirected_to post_url(created)
    assert created.approved?
    assert_equal "video", created.post_type
  end

  test "invalid post is not created" do
    sign_in users(:admin)
    assert_no_difference("Post.count") do
      post posts_url, params: { post: { title: "", post_type: "article" } }
    end
    assert_response :unprocessable_entity
  end

  test "admin updates and destroys a post" do
    sign_in users(:admin)
    patch post_url(@post), params: { post: { title: "Новый заголовок" } }
    assert_redirected_to post_url(@post)
    assert_equal "Новый заголовок", @post.reload.title

    assert_difference("Post.count", -1) { delete post_url(@post) }
    assert_redirected_to posts_url
  end
end
