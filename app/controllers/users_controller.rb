class UsersController < ApplicationController
  before_action :authenticate_user!

  def show
    @user = User.includes(:profile).find(params[:id])
    authorize! :read, @user
    @posts = @user.posts.approved.includes(:user, :category, :tags).order(created_at: :desc)
    @communities = @user.communities.popular.limit(6)
    @collab_boards = @user.collab_boards.opened.order(created_at: :desc).limit(4)
  end
end
