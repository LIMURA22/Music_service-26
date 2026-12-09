module UiHelper
  POST_TYPE_UI = {
    "article" => { label: "Статья", accent: :purple, icon: :article },
    "track" => { label: "Трек на фидбек", accent: :pink, icon: :music },
    "video" => { label: "Видео-урок", accent: :orange, icon: :video },
    "collab" => { label: "Коллаборация", accent: :white, icon: :collab }
  }.freeze

  POST_STATUS_LABELS = {
    "approved" => "Опубликован",
    "pending" => "На модерации",
    "rejected" => "Отклонён"
  }.freeze

  COLLAB_STATUS_LABELS = { "open" => "Открыто", "closed" => "Закрыто" }.freeze

  EXPERIENCE_LABELS = {
    "beginner" => "Начинающий",
    "intermediate" => "Любитель",
    "advanced" => "Опытный",
    "pro" => "Профи"
  }.freeze

  SORT_LABELS = {
    "new" => "Новые",
    "popular" => "Популярные",
    "discussed" => "Обсуждаемые",
    "viewed" => "Просматриваемые"
  }.freeze

  ACCENTS = %i[purple pink orange].freeze

  def post_type_ui(type) = POST_TYPE_UI.fetch(type.to_s, POST_TYPE_UI["article"])
  def post_type_label(type) = post_type_ui(type)[:label]
  def post_type_accent(type) = post_type_ui(type)[:accent]
  def post_type_options = POST_TYPE_UI.map { |key, ui| [ ui[:label], key ] }
  def experience_label(level) = EXPERIENCE_LABELS[level.to_s]
  def experience_options = EXPERIENCE_LABELS.map { |key, label| [ label, key ] }

  def accent_for(record)
    ACCENTS[record.id.to_i % ACCENTS.size]
  end

  def ru_date(time)
    return "" if time.blank?

    l(time.to_date, format: :long)
  end

  def ru_ago(time)
    return "" if time.blank?
    return "#{time_ago_in_words(time)} назад" if time > 7.days.ago

    l(time.to_date, format: time.year == Time.current.year ? "%-d %B" : :long)
  end

  def ru_plural(count, one, few, many)
    n = count.to_i.abs
    word = if (11..14).cover?(n % 100) then many
    elsif n % 10 == 1 then one
    elsif (2..4).cover?(n % 10) then few
    else many
    end
    "#{count} #{word}"
  end

  def video_embed_url(url)
    uri = URI.parse(url.to_s)
    host = uri.host.to_s.delete_prefix("www.").delete_prefix("m.")
    case host
    when "youtube.com"
      id = Rack::Utils.parse_query(uri.query)["v"]
      id ||= uri.path.split("/").last if uri.path.start_with?("/shorts/", "/embed/")
      "https://www.youtube.com/embed/#{id}" if id.present?
    when "youtu.be"
      "https://www.youtube.com/embed/#{uri.path.delete_prefix('/')}" if uri.path.length > 1
    end
  rescue URI::InvalidURIError
    nil
  end

  def nav_active?(path)
    path == root_path ? current_page?(root_path) : request.path.start_with?(path)
  end

  def team_member?
    user_signed_in? && can?(:manage, :all)
  end
end
