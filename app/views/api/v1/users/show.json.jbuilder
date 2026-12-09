json.data do
  json.partial! "api/v1/shared/author", user: @user

  profile = @user.profile
  json.profile do
    json.bio profile&.bio
    json.description profile&.description
    json.city profile&.city
    json.instrument profile&.instrument
    json.experience_level profile&.experience_level
    json.role_tags profile ? profile.role_tag_list : []
    json.links profile ? profile.link_list : []
  end

  json.contacts do
    json.telegram @user.telegram.presence
    json.vk @user.vk.presence
  end

  json.counters do
    json.posts @posts_count
    json.followers @user.followers.count
    json.followings @user.followings.count
  end

  json.posts_url api_v1_posts_url(author: @user.id)
  json.created_at @user.created_at
end
