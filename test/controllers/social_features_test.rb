require "test_helper"

class SocialFeaturesTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:admin)
    @post = posts(:guitar_basics)
    sign_in @admin
  end

  test "feed renders filters, category tree and post cards" do
    get posts_url(type: "article", sort: "popular")
    assert_response :success
    assert_select ".category-tree"
    assert_select ".tag.is-active", text: "Статья"
  end

  test "feed redirects on unknown filter" do
    get posts_url(type: "nope")
    assert_redirected_to posts_url
  end

  test "post page shows media toolbar and comment tree" do
    get post_url(@post)
    assert_response :success
    assert_select ".comments-thread"
    assert_select ".comment-replies .comment", minimum: 1
  end

  test "like and unlike a post" do
    post_record = posts(:reaper_track)
    assert_difference -> { post_record.reload.likes_count }, 1 do
      post post_like_url(post_record)
    end
    assert_difference -> { post_record.reload.likes_count }, -1 do
      delete post_like_url(post_record)
    end
  end

  test "like a comment" do
    comment = comments(:root_comment)
    assert_difference -> { comment.reload.likes_count }, 1 do
      post post_comment_like_url(@post, comment)
    end
  end

  test "bookmark a post and see it in saved" do
    post_record = posts(:reaper_track)
    post post_bookmark_url(post_record)
    assert @admin.bookmarks.exists?(post: post_record)

    get collections_url
    assert_response :success
    assert_select ".post-card h3", text: post_record.title

    delete post_bookmark_url(post_record)
    assert_not @admin.bookmarks.exists?(post: post_record)
  end

  test "create a collection" do
    assert_difference -> { @admin.collections.count }, 1 do
      post collections_url, params: { collection: { name: "Сведение" } }
    end
  end

  test "follow and unfollow a musician" do
    max = users(:max)
    @admin.active_subscriptions.where(following: max).destroy_all
    post user_subscription_url(max)
    assert @admin.followings.include?(max)
    delete user_subscription_url(max)
    assert_not @admin.reload.followings.include?(max)
  end

  test "musician profile page" do
    get user_url(users(:anya))
    assert_response :success
    assert_select ".profile-hero__name", text: users(:anya).display_name
  end

  test "update own profile with nested musician fields" do
    patch profile_url, params: { user: { name: "Админ", profile_attributes: { city: "Казань", instrument: "Бас" } } }
    assert_redirected_to user_url(@admin)
    assert_equal "Казань", @admin.reload.profile.city
  end

  test "communities: list, create, join and leave" do
    get communities_url
    assert_response :success

    post communities_url, params: { community: { name: "Барабанщики Казани", description: "Грув" } }
    community = Community.find_by!(name: "Барабанщики Казани")
    assert_equal @admin, community.owner

    other = communities(:moscow_guitarists)
    other.memberships.where(user: @admin).destroy_all
    post community_membership_url(other)
    assert other.members.include?(@admin)
    delete community_membership_url(other)
    assert_not other.reload.members.include?(@admin)
  end

  test "owner cannot leave own community" do
    community = Community.create!(name: "Своё", owner: @admin)
    delete community_membership_url(community)
    assert community.members.include?(@admin)
  end

  test "regular user is redirected from team-only pages" do
    sign_in users(:anya)
    get communities_url
    assert_redirected_to root_url
  end
end
