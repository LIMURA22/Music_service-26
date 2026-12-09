class CollectionsController < ApplicationController
  before_action :authenticate_user!

  def index
    authorize! :read, Collection
    @collections = current_user.collections.includes(:posts).order(created_at: :desc)
    @saved_posts = current_user.bookmarked_posts.approved.distinct
                               .includes(:user, :category, :tags).order(created_at: :desc)
    @collection = Collection.new
  end

  def show
    @collection = current_user.collections.find(params[:id])
    authorize! :read, @collection
    @posts = @collection.posts.approved.distinct.includes(:user, :category, :tags)
  end

  def create
    authorize! :create, Collection
    @collection = current_user.collections.build(collection_params)
    if @collection.save
      redirect_to collections_path, notice: "Коллекция «#{@collection.name}» создана."
    else
      redirect_to collections_path, alert: @collection.errors.full_messages.to_sentence
    end
  end

  def destroy
    collection = current_user.collections.find(params[:id])
    authorize! :destroy, collection
    collection.destroy
    redirect_to collections_path, notice: "Коллекция удалена."
  end

  private

  def collection_params
    params.expect(collection: [ :name, :description ])
  end
end
