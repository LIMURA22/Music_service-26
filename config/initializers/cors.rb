Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    extra_origins = ENV.fetch("CORS_ORIGINS", "").split(",").map(&:strip).reject(&:empty?)

    origins(
      %r{\Ahttps://([a-z0-9-]+\.)*vk-apps\.com\z},
      %r{\Ahttps://(m\.)?vk\.com\z},
      %r{\Ahttps://([a-z0-9-]+\.)*vk\.ru\z},
      %r{\Ahttps?://(localhost|127\.0\.0\.1)(:\d+)?\z},
      *extra_origins
    )

    resource "/api/*",
             headers: :any,
             methods: [ :get, :options, :head ],
             expose: [ "X-Total-Count" ],
             max_age: 600
  end
end
