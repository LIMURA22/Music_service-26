module Api
  module Paginatable
    extend ActiveSupport::Concern

    DEFAULT_PER_PAGE = 20
    MAX_PER_PAGE = 50

    private

    def paginate(scope)
      @pagination = {
        page: current_page,
        per_page: per_page,
        total: scope.count(:all)
      }
      @pagination[:total_pages] = (@pagination[:total].to_f / per_page).ceil
      response.set_header("X-Total-Count", @pagination[:total].to_s)

      scope.offset((current_page - 1) * per_page).limit(per_page)
    end

    def current_page
      [ params[:page].to_i, 1 ].max
    end

    def per_page
      requested = params[:per_page].presence&.to_i || DEFAULT_PER_PAGE
      requested.clamp(1, MAX_PER_PAGE)
    end
  end
end
