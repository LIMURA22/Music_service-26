class MembershipsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_community

  def create
    authorize! :create, CommunityMembership
    membership = @community.memberships.find_or_initialize_by(user: current_user)
    membership.save if membership.new_record?
    redirect_to @community, notice: "Добро пожаловать в «#{@community.name}»!"
  end

  def destroy
    membership = @community.memberships.find_by(user: current_user)
    if membership.nil?
      redirect_to @community
    elsif membership.role == "owner"
      redirect_to @community, alert: "Владелец не может выйти из своего сообщества."
    else
      authorize! :destroy, membership
      membership.destroy
      redirect_to @community, notice: "Вы вышли из сообщества."
    end
  end

  private

  def set_community
    @community = Community.find(params[:community_id])
  end
end
