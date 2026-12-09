require "test_helper"

class AuthPagesTest < ActionDispatch::IntegrationTest
  test "sign in page uses the auth shell in Russian" do
    get new_user_session_url
    assert_response :success
    assert_select ".auth-shell"
    assert_select "input[type=submit][value=?]", "Войти"
  end

  test "sign up and password pages render" do
    get new_user_registration_url
    assert_response :success
    get new_user_password_url
    assert_response :success
  end
end
