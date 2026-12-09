require "test_helper"

class PostTest < ActiveSupport::TestCase
  test "valid with title and known type" do
    post = Post.new(title: "Новый пост", post_type: "track", user: users(:anya))
    assert post.valid?
  end

  test "requires title" do
    post = Post.new(title: "")
    assert_not post.valid?
    assert post.errors.of_kind?(:title, :blank)
  end

  test "rejects unknown post type" do
    post = Post.new(title: "Пост", post_type: "podcast")
    assert_not post.valid?
    assert post.errors.key?(:post_type)
  end

  test "video_url must be http(s) link" do
    post = Post.new(title: "Урок", post_type: "video", video_url: "javascript:alert(1)")
    assert_not post.valid?
    assert post.errors.key?(:video_url)

    post.video_url = "https://www.youtube.com/watch?v=abc"
    assert post.valid?
  end

  test "status predicates" do
    assert posts(:guitar_basics).approved?
    assert posts(:pending_post).pending?
    assert_not posts(:pending_post).rejected?
  end

  test "in_category includes posts from subcategories" do
    result = Post.in_category(categories(:instruments))
    assert_includes result, posts(:guitar_basics)
    assert_includes result, posts(:pending_post)
    assert_not_includes result, posts(:reaper_track)
  end

  test "tagged_with filters by tag name" do
    assert_equal [ posts(:reaper_track) ], Post.tagged_with("reaper").to_a
  end

  test "search is case-insensitive over title and description" do
    assert_includes Post.search("ФЛАЖОЛЕТЫ"), posts(:guitar_basics)
    assert_includes Post.search("фидбек"), posts(:reaper_track)
    assert_empty Post.search("укулеле")
  end

  test "search is case-insensitive for cyrillic in title" do
    assert_equal [ posts(:guitar_basics) ], Post.search("ФЛАЖОЛЕТЫ НА ГИТАРЕ").to_a
  end

  test "search escapes LIKE wildcards" do
    assert_empty Post.search("%")
    assert_empty Post.search("_")
  end

  test "destroying a post removes its comments, including soft-deleted ones and replies" do
    post = posts(:guitar_basics)
    assert_difference -> { Comment.count }, -3 do
      post.destroy!
    end
  end

  test "sorted_by popular orders by likes" do
    assert_equal posts(:guitar_basics), Post.approved.sorted_by("popular").first
  end

  test "sorted_by falls back to newest for unknown sort" do
    assert_equal posts(:reaper_track), Post.approved.sorted_by("whatever").first
  end

  test "register_view! increments views without touching updated_at" do
    post = posts(:guitar_basics)
    updated_at = post.updated_at
    assert_difference -> { post.reload.views_count }, 1 do
      post.register_view!
    end
    assert_equal updated_at.to_i, post.reload.updated_at.to_i
  end
end
