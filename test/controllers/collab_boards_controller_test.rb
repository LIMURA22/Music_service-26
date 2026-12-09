require "test_helper"

class CollabBoardsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @collab_board = collab_boards(:open_board)
    sign_in users(:anya)
  end

  test "index with search and city works on SQLite" do
    get collab_boards_url(search: "барабан", city: "Москва")
    assert_response :success
  end

  test "show" do
    get collab_board_url(@collab_board)
    assert_response :success
  end

  test "create belongs to current user" do
    assert_difference("CollabBoard.count") do
      post collab_boards_url, params: { collab_board: { title: "Ищу клавишника", looking_for: "Клавишник",
                                                        city: "Москва", genre: "Джаз" } }
    end
    assert_equal users(:anya), CollabBoard.order(:id).last.user
    assert_redirected_to collab_board_url(CollabBoard.order(:id).last)
  end

  test "update can close the listing" do
    patch collab_board_url(@collab_board), params: { collab_board: { status: "closed" } }
    assert_redirected_to collab_board_url(@collab_board)
    assert_equal "closed", @collab_board.reload.status
  end

  test "guest is redirected to sign in" do
    sign_out :user
    get collab_boards_url
    assert_redirected_to new_user_session_url
  end
end
