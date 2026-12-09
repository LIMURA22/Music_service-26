require "test_helper"

class SubscriptionTest < ActiveSupport::TestCase
  test "cannot follow yourself" do
    subscription = Subscription.new(follower: users(:anya), following: users(:anya))
    assert_not subscription.valid?
  end

  test "cannot follow the same user twice" do
    subscription = Subscription.new(follower: users(:anya), following: users(:admin))
    assert_not subscription.valid?
  end

  test "valid subscription" do
    assert Subscription.new(follower: users(:admin), following: users(:anya)).valid?
  end
end
