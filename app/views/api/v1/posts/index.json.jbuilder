json.data @posts, partial: "api/v1/posts/post", as: :post
json.partial! "api/v1/shared/meta", pagination: @pagination
