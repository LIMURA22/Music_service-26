require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  test "promo page is public" do
    get root_url
    assert_response :success
  end

  test "about page is public" do
    get about_url
    assert_response :success
  end

  test "developers page is public" do
    get developers_url
    assert_response :success
    assert_select "table.endpoint-table"
  end

  test "promo shows latest approved posts" do
    get root_url
    assert_select ".post-card", minimum: 1
    assert_select "#cta-title", text: "Присоединяйся!"
  end
end
