json.id tag.id
json.name tag.name
json.posts_count posts_counts.fetch(tag.id, 0)
json.posts_url api_v1_posts_url(tag: tag.name)
