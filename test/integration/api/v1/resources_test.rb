require "test_helper"

module Api
  module V1
    class ResourcesTest < ActionDispatch::IntegrationTest
      test "root lists endpoints" do
        get api_v1_root_url
        assert_response :success
        assert_equal "read-only", json_body["data"]["access"]
        assert json_body["data"]["endpoints"].key?("posts")
      end

      test "comments of a post are paginated roots with replies" do
        get api_v1_post_comments_url(posts(:guitar_basics))
        assert_response :success
        assert_equal [ comments(:root_comment).id ], json_body["data"].map { |c| c["id"] }
        assert_equal 1, json_body["meta"]["total"]
      end

      test "comments of hidden post return 404" do
        get api_v1_post_comments_url(posts(:pending_post))
        assert_response :not_found
      end

      test "categories index is a tree with approved posts counts" do
        get api_v1_categories_url
        assert_response :success

        instruments = json_body["data"].find { |c| c["slug"] == "instrumenty" }
        assert_equal [ "gitara" ], instruments["children"].map { |c| c["slug"] }
        assert_equal 1, instruments["children"].first["posts_count"]
        assert_not json_body["data"].any? { |c| c["slug"] == "gitara" }, "subcategory must not be a root"
      end

      test "category show by slug" do
        get api_v1_category_url("gitara")
        assert_response :success
        assert_equal "Инструменты", json_body["data"]["parent"]["name"]
      end

      test "tags index with posts counts" do
        get api_v1_tags_url
        counts = json_body["data"].to_h { |tag| [ tag["name"], tag["posts_count"] ] }
        assert_equal({ "reaper" => 1, "новичкам" => 1 }, counts)
      end

      test "tag show" do
        get api_v1_tag_url(tags(:reaper))
        assert_equal "reaper", json_body["data"]["name"]
      end

      test "user profile is public without email" do
        get api_v1_user_url(users(:anya))
        assert_response :success

        data = json_body["data"]
        assert_equal "Аня", data["name"]
        assert_equal "Москва", data["profile"]["city"]
        assert_equal [ "гитарист", "вокалист" ], data["profile"]["role_tags"]
        assert_equal({ "posts" => 1, "followers" => 0, "followings" => 1 }, data["counters"])
        assert_no_match(/anya@music-service\.com/, response.body)
      end

      test "hidden user profile returns 404" do
        get api_v1_user_url(users(:max))
        assert_response :not_found
      end

      test "collab boards show only open by default" do
        get api_v1_collab_boards_url
        assert_equal [ collab_boards(:open_board).id ], json_body["data"].map { |b| b["id"] }

        get api_v1_collab_boards_url(status: "closed")
        assert_equal [ collab_boards(:closed_board).id ], json_body["data"].map { |b| b["id"] }
      end

      test "collab boards filter by city and query" do
        get api_v1_collab_boards_url(city: "москва", q: "барабан")
        assert_equal 1, json_body["data"].size

        get api_v1_collab_boards_url(city: "Казань")
        assert_empty json_body["data"]
      end

      test "collab board show" do
        get api_v1_collab_board_url(collab_boards(:open_board))
        assert_equal "Барабанщик", json_body["data"]["looking_for"]
      end

      test "communities index and search" do
        get api_v1_communities_url(q: "гитар")
        assert_equal [ "Гитаристы Москвы" ], json_body["data"].map { |c| c["name"] }

        get api_v1_communities_url(q: "укулеле")
        assert_empty json_body["data"]
      end

      test "community show lists members" do
        get api_v1_community_url(communities(:moscow_guitarists))
        assert_response :success
        assert_equal [ [ "Аня", "owner" ] ], json_body["data"]["members"].map { |m| [ m["name"], m["role"] ] }
      end
    end
  end
end
