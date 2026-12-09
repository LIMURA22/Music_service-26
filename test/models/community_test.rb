require "test_helper"

class CommunityTest < ActiveSupport::TestCase
  test "owner becomes member with owner role" do
    community = Community.create!(name: "Reaper по-русски", owner: users(:admin))
    membership = community.memberships.find_by(user: users(:admin))
    assert_equal "owner", membership.role
    assert_equal 1, community.reload.members_count
  end

  test "name must be unique case-insensitively" do
    community = Community.new(name: "гитаристы москвы", owner: users(:admin))
    assert_not community.valid?
  end

  test "joining increments members_count" do
    community = communities(:moscow_guitarists)
    assert_difference -> { community.reload.members_count }, 1 do
      community.memberships.create!(user: users(:admin))
    end
  end

  test "user cannot join twice" do
    membership = CommunityMembership.new(user: users(:anya), community: communities(:moscow_guitarists))
    assert_not membership.valid?
  end

  test "membership role must be known" do
    membership = CommunityMembership.new(user: users(:admin), community: communities(:moscow_guitarists), role: "king")
    assert_not membership.valid?
  end
end
