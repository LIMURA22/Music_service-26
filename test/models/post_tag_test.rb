require "test_helper"

class PostTagTest < ActiveSupport::TestCase
  test "same tag cannot be attached to a post twice" do
    duplicate = PostTag.new(post: posts(:reaper_track), tag: tags(:reaper))
    assert_not duplicate.valid?
  end
end
