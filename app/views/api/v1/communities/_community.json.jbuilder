json.extract! community, :id, :name, :description, :members_count
json.cover_url absolute_url(community.cover_image)
json.owner { json.partial! "api/v1/shared/author", user: community.owner }
json.created_at community.created_at
json.url api_v1_community_url(community)
