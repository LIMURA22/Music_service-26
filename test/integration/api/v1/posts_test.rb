require "test_helper"

module Api
  module V1
    class PostsTest < ActionDispatch::IntegrationTest
      test "index returns approved posts with pagination meta" do
        get api_v1_posts_url
        assert_response :success
        assert_equal "application/json", response.media_type

        ids = json_body["data"].map { |post| post["id"] }
        assert_equal [ posts(:reaper_track).id, posts(:guitar_basics).id ], ids
        assert_not_includes ids, posts(:pending_post).id
        assert_equal({ "page" => 1, "per_page" => 20, "total" => 2, "total_pages" => 1 }, json_body["meta"])
        assert_equal "2", response.headers["X-Total-Count"]
      end

      test "index card has the fields the mini app needs" do
        get api_v1_posts_url(tag: "новичкам")
        card = json_body["data"].first

        assert_equal "Флажолеты на гитаре для новичков", card["title"]
        assert_equal "article", card["post_type"]
        assert_equal({ "id" => categories(:guitar).id, "name" => "Гитара", "slug" => "gitara" }, card["category"])
        assert_equal [ "новичкам" ], card["tags"].map { |tag| tag["name"] }
        assert_equal "Аня", card["author"]["name"]
        assert_equal({ "likes" => 1, "comments" => 2, "views" => 10 }, card["counters"])
      end

      test "author never contains email" do
        get api_v1_posts_url
        assert_no_match(/@music-service\.com/, response.body)
      end

      test "index filters by category, type, query and sorts" do
        get api_v1_posts_url(category: "instrumenty")
        assert_equal [ posts(:guitar_basics).id ], json_body["data"].map { |p| p["id"] }

        get api_v1_posts_url(type: "track")
        assert_equal [ posts(:reaper_track).id ], json_body["data"].map { |p| p["id"] }

        get api_v1_posts_url(q: "сведение")
        assert_equal [ posts(:reaper_track).id ], json_body["data"].map { |p| p["id"] }

        get api_v1_posts_url(sort: "popular")
        assert_equal posts(:guitar_basics).id, json_body["data"].first["id"]
      end

      test "pagination limits page size" do
        get api_v1_posts_url(per_page: 1, page: 2)
        assert_equal [ posts(:guitar_basics).id ], json_body["data"].map { |p| p["id"] }
        assert_equal 2, json_body["meta"]["total_pages"]

        get api_v1_posts_url(per_page: 1000)
        assert_equal 50, json_body["meta"]["per_page"]
      end

      test "unknown type returns 400" do
        get api_v1_posts_url(type: "podcast")
        assert_response :bad_request
        assert_equal 400, json_body["error"]["status"]
      end

      test "unknown category returns 404" do
        get api_v1_posts_url(category: "nope")
        assert_response :not_found
      end

      test "show returns full post with breadcrumbs and comment tree" do
        post = posts(:guitar_basics)
        get api_v1_post_url(post)
        assert_response :success

        data = json_body["data"]
        assert_equal post.description, data["description"]
        assert_equal [ "Инструменты", "Гитара" ], data["breadcrumbs"].map { |c| c["name"] }

        assert_equal 1, data["comments"].size
        root = data["comments"].first
        assert_equal comments(:root_comment).id, root["id"]
        assert_equal [ comments(:reply).id ], root["replies"].map { |r| r["id"] }
        assert_not_includes response.body, comments(:deleted_comment).body
      end

      test "show counts a view" do
        post = posts(:guitar_basics)
        assert_difference -> { post.reload.views_count }, 1 do
          get api_v1_post_url(post)
        end
      end

      test "show hides posts that are not approved" do
        get api_v1_post_url(posts(:pending_post))
        assert_response :not_found
        assert_equal "Запись не найдена", json_body["error"]["message"]
      end

      test "CORS allows VK mini app origin" do
        get api_v1_posts_url, headers: { "Origin" => "https://stage-app51234.vk-apps.com" }
        assert_equal "https://stage-app51234.vk-apps.com", response.headers["Access-Control-Allow-Origin"]
      end

      test "CORS does not allow unknown origin" do
        get api_v1_posts_url, headers: { "Origin" => "https://evil.example.com" }
        assert_nil response.headers["Access-Control-Allow-Origin"]
      end
    end
  end
end
