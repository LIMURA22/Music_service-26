class SubscriptionsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_user

  def create
    authorize! :create, Subscription
    subscription = current_user.active_subscriptions.find_or_initialize_by(following: @user)

    if subscription.persisted? || subscription.save
      redirect_back fallback_location: user_path(@user), notice: "Вы подписались на #{@user.display_name}."
    else
      redirect_back fallback_location: user_path(@user), alert: subscription.errors.full_messages.to_sentence
    end
  end

  def destroy
    subscription = current_user.active_subscriptions.find_by(following: @user)
    if subscription
      authorize! :destroy, subscription
      subscription.destroy
    end
    redirect_back fallback_location: user_path(@user), notice: "Подписка отменена."
  end

  private

  def set_user
    @user = User.find(params[:user_id])
  end
end
