json.id comment.id
json.body comment.body
json.parent_id comment.parent_id
json.likes_count comment.likes_count
json.author { json.partial! "api/v1/shared/author", user: comment.user }
json.created_at comment.created_at
json.replies comment.replies, partial: "api/v1/comments/comment", as: :comment
