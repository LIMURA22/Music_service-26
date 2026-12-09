if user
  json.id user.id
  json.name user.display_name
  json.avatar_url absolute_url(user.avatar.url)
else
  json.nil!
end
