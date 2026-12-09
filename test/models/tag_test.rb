require "test_helper"

class TagTest < ActiveSupport::TestCase
  test "name is required and unique" do
    assert_not Tag.new(name: "").valid?
    assert_not Tag.new(name: "REAPER").valid?
    assert Tag.new(name: "ableton").valid?
  end

  test "posts through post_tags" do
    assert_includes tags(:reaper).posts, posts(:reaper_track)
  end
end
