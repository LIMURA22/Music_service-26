json.data do
  json.partial! "api/v1/posts/post", post: @post
  json.description @post.description
  json.audio_url absolute_url(@post.audio_file.url)
  json.video_url @post.video_url

  json.breadcrumbs [ @post.category&.parent, @post.category ].compact do |category|
    json.extract! category, :id, :name, :slug
  end

  json.comments @comments, partial: "api/v1/comments/comment", as: :comment
end
