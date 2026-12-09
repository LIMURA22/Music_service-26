module Api
  module V1
    class BaseController < ActionController::API
      include Api::Paginatable

      rate_limit to: 120, within: 1.minute,
                 with: -> { render_error(:too_many_requests, "Слишком много запросов, попробуйте через минуту") }

      rescue_from ActiveRecord::RecordNotFound do
        render_error(:not_found, "Запись не найдена")
      end

      rescue_from ActionController::ParameterMissing, PostsQuery::InvalidFilter do |error|
        render_error(:bad_request, error.message)
      end

      helper_method :absolute_url

      private

      def render_error(status, message)
        code = Rack::Utils.status_code(status)
        render json: { error: { status: code, message: message } }, status: status
      end

      def absolute_url(path)
        return if path.blank?
        return path if path.start_with?("http://", "https://")

        "#{request.base_url}#{path}"
      end
    end
  end
end
