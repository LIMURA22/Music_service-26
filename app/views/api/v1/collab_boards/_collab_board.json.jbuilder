json.extract! collab_board, :id, :title, :description, :looking_for, :genre, :city, :status, :deadline
json.author { json.partial! "api/v1/shared/author", user: collab_board.user }
json.created_at collab_board.created_at
json.url api_v1_collab_board_url(collab_board)
