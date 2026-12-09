require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "profile is created together with user" do
    user = User.create!(email: "new@music-service.com", password: "Password123")
    assert_not_nil user.profile
    assert user.profile.persisted?
  end

  test "display_name prefers name" do
    assert_equal "Аня", users(:anya).display_name
  end

  test "display_name never exposes email" do
    assert_equal "max", users(:max).display_name
    assert_equal "admin", User.new(email: "admin@x.ru").display_name
  end

  test "followers and followings" do
    assert_includes users(:anya).followings, users(:admin)
    assert_includes users(:admin).followers, users(:anya)
  end

  test "communities through memberships" do
    assert_includes users(:anya).communities, communities(:moscow_guitarists)
  end

  test "bookmarked posts" do
    assert_includes users(:anya).bookmarked_posts, posts(:reaper_track)
  end

  test "searchable scope hides private profiles" do
    assert_not_includes User.searchable, users(:max)
  end
end
