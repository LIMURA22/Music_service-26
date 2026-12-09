class CommunitiesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_community, only: %i[show edit update destroy]

  def index
    authorize! :read, Community
    @communities = Community.search(params[:q]).popular.includes(:owner)
  end

  def show
    authorize! :read, @community
    @posts = @community.posts.approved.includes(:user, :category, :tags).order(created_at: :desc)
    @members = @community.memberships.includes(:user).order(:created_at).limit(12)
    @membership = @community.memberships.find_by(user: current_user)
  end

  def new
    authorize! :create, Community
    @community = Community.new
  end

  def create
    authorize! :create, Community
    @community = Community.new(community_params.merge(owner: current_user))
    if @community.save
      redirect_to @community, notice: "Сообщество создано. Вы — его владелец."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize! :update, @community
  end

  def update
    authorize! :update, @community
    if @community.update(community_params)
      redirect_to @community, notice: "Сообщество обновлено."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize! :destroy, @community
    @community.destroy
    redirect_to communities_path, notice: "Сообщество удалено."
  end

  private

  def set_community
    @community = Community.find(params[:id])
  end

  def community_params
    params.expect(community: [ :name, :description ])
  end
end
