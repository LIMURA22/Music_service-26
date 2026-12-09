class BookmarksController < ApplicationController
  before_action :authenticate_user!
  before_action :set_post

  def create
    authorize! :create, Bookmark
    collection = current_user.collections.find_by(id: params[:collection_id])
    bookmark = current_user.bookmarks.find_or_initialize_by(post: @post, collection: collection)

    if bookmark.persisted? || bookmark.save
      notice = collection ? "Добавлено в коллекцию «#{collection.name}»." : "Пост сохранён в закладки."
      redirect_back fallback_location: post_path(@post), notice: notice
    else
      redirect_back fallback_location: post_path(@post), alert: "Не удалось сохранить пост."
    end
  end

  def destroy
    bookmarks = current_user.bookmarks.where(post: @post)
    authorize! :destroy, bookmarks.first || Bookmark
    bookmarks.destroy_all
    redirect_back fallback_location: post_path(@post), notice: "Пост убран из сохранённого."
  end

  private

  def set_post
    @post = Post.approved.find(params[:post_id])
  end
end
