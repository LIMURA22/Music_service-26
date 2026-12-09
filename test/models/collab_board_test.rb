require "test_helper"

class CollabBoardTest < ActiveSupport::TestCase
  test "requires title and looking_for" do
    board = CollabBoard.new(user: users(:anya))
    assert_not board.valid?
    assert board.errors.key?(:title)
    assert board.errors.key?(:looking_for)
  end

  test "status must be open or closed" do
    board = collab_boards(:open_board)
    board.status = "archived"
    assert_not board.valid?
  end

  test "opened scope" do
    assert_includes CollabBoard.opened, collab_boards(:open_board)
    assert_not_includes CollabBoard.opened, collab_boards(:closed_board)
  end

  test "filter_by_search works on SQLite without ILIKE" do
    assert_equal [ collab_boards(:open_board) ], CollabBoard.filter_by_search("БАРАБАН").to_a
    assert_equal CollabBoard.count, CollabBoard.filter_by_search("").count
  end

  test "in_city is case-insensitive and blank means all" do
    assert_equal [ collab_boards(:open_board) ], CollabBoard.in_city("москва").to_a
    assert_equal CollabBoard.count, CollabBoard.in_city(nil).count
  end
end
