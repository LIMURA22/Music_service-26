module Api
  module V1
    class UsersController < BaseController
      def show
        @user = User.searchable.includes(:profile).find(params[:id])
        @posts_count = @user.posts.approved.count
      end
    end
  end
end
