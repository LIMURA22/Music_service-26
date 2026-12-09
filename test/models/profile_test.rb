require "test_helper"

class ProfileTest < ActiveSupport::TestCase
  test "role_tag_list splits by comma" do
    assert_equal [ "гитарист", "вокалист" ], profiles(:anya_profile).role_tag_list
  end

  test "link_list splits by line" do
    assert_equal [ "https://vk.com/anya", "https://t.me/anya_guitar" ], profiles(:anya_profile).link_list
  end

  test "experience level must be known" do
    profile = profiles(:anya_profile)
    profile.experience_level = "god"
    assert_not profile.valid?
  end

  test "empty profile is valid" do
    assert profiles(:admin_profile).valid?
    assert_equal [], profiles(:admin_profile).role_tag_list
  end
end
