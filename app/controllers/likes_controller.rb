class LikesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_likeable

  def create
    authorize! :create, Like
    like = @likeable.likes.find_or_initialize_by(user: current_user)

    if like.persisted? || like.save
      redirect_back fallback_location: fallback_path
    else
      redirect_back fallback_location: fallback_path, alert: "Не удалось поставить лайк."
    end
  end

  def destroy
    like = @likeable.likes.find_by(user: current_user)
    return redirect_back(fallback_location: fallback_path) unless like

    authorize! :destroy, like
    like.destroy
    redirect_back fallback_location: fallback_path
  end

  private

  def set_likeable
    @likeable = if params[:comment_id]
                  Comment.active.where(post_id: params[:post_id]).find(params[:comment_id])
    else
                  Post.find(params[:post_id])
    end
  end

  def fallback_path
    post_path(params[:post_id])
  end
end
