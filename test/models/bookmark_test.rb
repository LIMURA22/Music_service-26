require "test_helper"

class BookmarkTest < ActiveSupport::TestCase
  test "post cannot be saved to the same collection twice" do
    bookmark = Bookmark.new(user: users(:anya), post: posts(:reaper_track), collection: collections(:anya_favorites))
    assert_not bookmark.valid?
  end

  test "cannot save into someone else's collection" do
    bookmark = Bookmark.new(user: users(:admin), post: posts(:guitar_basics), collection: collections(:anya_favorites))
    assert_not bookmark.valid?
    assert bookmark.errors.key?(:collection)
  end

  test "bookmark without collection is allowed" do
    assert Bookmark.new(user: users(:admin), post: posts(:guitar_basics)).valid?
  end

  test "collection requires name" do
    assert_not Collection.new(user: users(:admin), name: "").valid?
  end
end
