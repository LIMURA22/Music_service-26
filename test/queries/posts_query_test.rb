require "test_helper"

class PostsQueryTest < ActiveSupport::TestCase
  def query(params = {})
    PostsQuery.new(ActionController::Parameters.new(params)).call
  end

  test "returns only approved posts, newest first" do
    assert_equal [ posts(:reaper_track), posts(:guitar_basics) ], query.to_a
  end

  test "filters by category slug including subcategories" do
    assert_equal [ posts(:guitar_basics) ], query(category: "instrumenty").to_a
  end

  test "filters by tag, case-insensitive" do
    assert_equal [ posts(:reaper_track) ], query(tag: "REAPER").to_a
  end

  test "filters by type and author" do
    assert_equal [ posts(:reaper_track) ], query(type: "track").to_a
    assert_equal [ posts(:guitar_basics) ], query(author: users(:anya).id).to_a
  end

  test "raises InvalidFilter for unknown type" do
    assert_raises(PostsQuery::InvalidFilter) { query(type: "podcast").to_a }
  end

  test "raises RecordNotFound for unknown category" do
    assert_raises(ActiveRecord::RecordNotFound) { query(category: "nope").to_a }
  end
end
