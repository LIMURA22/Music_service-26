json.id post.id
json.title post.title
json.excerpt post.description.to_s.truncate(200)
json.post_type post.post_type
json.cover_url absolute_url(post.post_image.url)
json.has_audio post.audio_file.present?
json.has_video post.video_url.present?

json.category do
  if post.category
    json.id post.category.id
    json.name post.category.name
    json.slug post.category.slug
  else
    json.nil!
  end
end

json.tags post.tags, :id, :name
json.author { json.partial! "api/v1/shared/author", user: post.user }

json.counters do
  json.likes post.likes_count
  json.comments post.comments_count
  json.views post.views_count
end

json.created_at post.created_at
json.url api_v1_post_url(post)
