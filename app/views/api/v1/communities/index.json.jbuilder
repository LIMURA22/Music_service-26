json.data @communities, partial: "api/v1/communities/community", as: :community
json.partial! "api/v1/shared/meta", pagination: @pagination
