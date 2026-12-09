json.id category.id
json.name category.name
json.slug category.slug
json.parent_id category.parent_id
json.posts_count posts_counts.fetch(category.id, 0)
json.posts_url api_v1_posts_url(category: category.slug)
