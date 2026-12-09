module Api
  module V1
    class CollabBoardsController < BaseController
      def index
        boards = CollabBoard.where(status: status_filter)
                            .filter_by_search(params[:q])
                            .in_city(params[:city])
                            .includes(:user)
                            .order(created_at: :desc)
        @collab_boards = paginate(boards)
      end

      def show
        @collab_board = CollabBoard.includes(:user).find(params[:id])
      end

      private

      def status_filter
        CollabBoard::STATUSES.include?(params[:status]) ? params[:status] : "open"
      end
    end
  end
end
