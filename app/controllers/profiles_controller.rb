class ProfilesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_user

  def edit
    authorize! :update, @user
  end

  def update
    authorize! :update, @user
    if @user.update(user_params)
      redirect_to user_path(@user), notice: "Профиль сохранён."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_user
    @user = current_user
    @user.build_profile if @user.profile.nil?
  end

  def user_params
    params.expect(user: [ :name, :avatar, :telegram, :vk, :is_searchable,
                          { profile_attributes: [ :id, :bio, :description, :city, :instrument,
                                                  :experience_level, :role_tags, :links ] } ])
  end
end
