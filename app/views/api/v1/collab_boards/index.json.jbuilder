json.data @collab_boards, partial: "api/v1/collab_boards/collab_board", as: :collab_board
json.partial! "api/v1/shared/meta", pagination: @pagination
