json.data do
  json.partial! "api/v1/communities/community", community: @community

  json.members @memberships do |membership|
    json.partial! "api/v1/shared/author", user: membership.user
    json.role membership.role
  end
end
