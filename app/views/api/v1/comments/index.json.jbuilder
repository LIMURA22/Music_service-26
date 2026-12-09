json.data @comments, partial: "api/v1/comments/comment", as: :comment
json.partial! "api/v1/shared/meta", pagination: @pagination
