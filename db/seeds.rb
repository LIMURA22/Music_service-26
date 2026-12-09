@raw_text = "Медиасервис для музыкантов — платформа, где гитаристы, пианисты, вокалисты и продюсеры делятся теорией музыки, лайфхаками, разборами приёмов, гайдами по DAW и получают обратную связь по своим трекам."
@words = @raw_text.downcase.gsub(/[—.—,«»:()]/, '').gsub(/  /, ' ').split(' ')

CATEGORIES = {
  "Теория" => [ "Гармония", "Ритм", "Сольфеджио" ],
  "Инструменты" => [ "Гитара", "Фортепиано", "Вокал", "Барабаны" ],
  "Продакшн" => [ "Reaper", "Ableton", "FL Studio", "Сведение и мастеринг" ],
  "Треки" => [],
  "Сообщество" => [],
  "Индустрия" => [ "Продвижение", "Авторское право" ]
}.freeze

TAGS = [ "новичкам", "флажолет", "сведение", "reaper", "теория", "лайфхаки", "обзор", "ableton", "аккорды", "фидбек" ].freeze

PROFILES = [
  { bio: "Гитарист-самоучка", city: "Москва", instrument: "Гитара", experience_level: "beginner", role_tags: "гитарист" },
  { bio: "Битмейкер, пишу в Reaper", city: "Санкт-Петербург", instrument: "DAW", experience_level: "intermediate", role_tags: "продюсер, битмейкер" },
  { bio: "Преподаю фортепиано 10 лет", city: "Казань", instrument: "Фортепиано", experience_level: "pro", role_tags: "преподаватель, пианист" },
  { bio: "Вокалистка, ищу группу", city: "Москва", instrument: "Вокал", experience_level: "advanced", role_tags: "вокалист" }
].freeze

COMMUNITIES = [
  [ "Гитаристы Москвы", "Встречи, джемы и обмен опытом для гитаристов столицы." ],
  [ "Reaper по-русски", "Разбираем Reaper: шаблоны, плагины, горячие клавиши." ],
  [ "Начинающие продюсеры", "Показываем треки, получаем фидбек, растём вместе." ]
].freeze

COLLABS = [
  { title: "Ищу барабанщика для инди-рок проекта", looking_for: "Барабанщик", genre: "Инди-рок", city: "Москва" },
  { title: "Нужен вокалист на фит", looking_for: "Вокалист", genre: "Хип-хоп", city: "Санкт-Петербург" },
  { title: "Ищу басиста для джем-сессий", looking_for: "Басист", genre: "Фанк", city: "Казань" }
].freeze

def seed
  reset_db
  create_users(4)
  create_categories
  create_tags
  create_posts(16)
  create_comments(2..5)
  create_replies
  create_likes
  create_communities
  create_collab_boards
  create_collections
  create_subscriptions
end

def reset_db
  Rake::Task['db:drop'].invoke
  Rake::Task['db:create'].invoke
  Rake::Task['db:migrate'].invoke
end

def create_sentence
  sentence_words = []
  (10..20).to_a.sample.times do
    sentence_words << @words.sample
  end
  sentence_words.join(' ').capitalize + '.'
end

def create_users(quantity)
  quantity.times do |i|
    user = User.create!(
      email: "user#{i + 1}@music-service.com",
      name: [ "Аня", "Макс", "Ольга Петровна", "Лиза" ][i] || "Музыкант #{i + 1}",
      password: "Password123",
      password_confirmation: "Password123",
      admin: i.zero?
    )
    user.profile.update!(PROFILES[i % PROFILES.size])
    puts "User with id #{user.id} just created (admin: #{user.admin})"
  end
end

def upload_random_image
  uploader = PostImageUploader.new(Post.new, :post_image)
  images = Dir.glob(File.join(Rails.root, 'public/autoupload/posts', '*'))
  if images.any?
    uploader.cache!(File.open(images.sample))
  end
  uploader
end

def create_categories
  CATEGORIES.each_with_index do |(name, children), index|
    parent = Category.create!(name: name, position: index)
    children.each_with_index do |child_name, child_index|
      Category.create!(name: child_name, parent: parent, position: child_index)
    end
  end
  puts "Categories created: #{Category.count}"
end

def create_tags
  TAGS.each { |tag_name| Tag.find_or_create_by!(name: tag_name) }
  puts "Tags created"
end

def post_media_attributes(post_type)
  case post_type
  when "video" then { video_url: "https://www.youtube.com/watch?v=dQw4w9WgXcQ" }
  else {}
  end
end

def create_posts(quantity)
  authors = User.where(admin: false).to_a
  tags = Tag.all.to_a
  categories = Category.all.to_a

  quantity.times do
    post_type = Post::POST_TYPES.sample
    post = Post.create!(
      title: create_sentence.truncate(120),
      description: create_sentence,
      user: authors.sample,
      status: 'approved',
      post_type: post_type,
      post_image: upload_random_image,
      category: categories.sample,
      **post_media_attributes(post_type)
    )
    post.tags << tags.sample(rand(1..3))

    puts "Post with id #{post.id} (#{post.post_type}) just created by user #{post.user_id}"
  end
end

def create_comments(quantity)
  users = User.all.to_a
  Post.all.each do |post|
    quantity.to_a.sample.times do
      comment = Comment.create!(post: post, body: create_sentence, user: users.sample)
      puts "Comment with id #{comment.id} for post with id #{comment.post_id} just created"
    end
  end
end

def create_replies
  users = User.all.to_a
  Comment.roots.find_each do |comment|
    rand(0..2).times do
      Comment.create!(post_id: comment.post_id, parent: comment, body: create_sentence, user: users.sample)
    end
  end
  puts "Replies created: #{Comment.where.not(parent_id: nil).count}"
end

def create_likes
  users = User.all.to_a
  Post.all.each do |post|
    users.sample(rand(0..users.size)).each { |user| Like.create!(user: user, likeable: post) }
  end
  Comment.all.sample(10).each { |comment| Like.create!(user: users.sample, likeable: comment) }
  puts "Likes created: #{Like.count}"
end

def create_communities
  users = User.all.to_a
  COMMUNITIES.each do |name, description|
    community = Community.create!(name: name, description: description, owner: users.sample)
    (users - [ community.owner ]).sample(2).each { |user| community.memberships.create!(user: user) }
  end
  Post.all.sample(4).each { |post| post.update!(community: Community.all.sample) }
  puts "Communities created: #{Community.count}"
end

def create_collab_boards
  users = User.all.to_a
  COLLABS.each do |attrs|
    CollabBoard.create!(attrs.merge(user: users.sample, description: create_sentence, deadline: 1.month.from_now.to_date))
  end
  puts "Collab boards created: #{CollabBoard.count}"
end

def create_collections
  User.all.each do |user|
    collection = user.collections.create!(name: "Избранное", description: "Сохранённые материалы")
    Post.all.sample(3).each { |post| user.bookmarks.create!(post: post, collection: collection) }
  end
  puts "Collections created: #{Collection.count}, bookmarks: #{Bookmark.count}"
end

def create_subscriptions
  users = User.all.to_a
  users.each do |user|
    (users - [ user ]).sample(2).each { |other| user.active_subscriptions.create!(following: other) }
  end
  puts "Subscriptions created: #{Subscription.count}"
end

seed
