module Api
  module V1
    class RootController < BaseController
      def index
        render json: {
          data: {
            name: "Melotoria API",
            version: "v1",
            access: "read-only",
            endpoints: ENDPOINTS
          }
        }
      end

      ENDPOINTS = {
        posts: "/api/v1/posts?category=&tag=&type=&author=&community=&q=&sort=new|popular|discussed|viewed&page=&per_page=",
        post: "/api/v1/posts/:id",
        post_comments: "/api/v1/posts/:post_id/comments",
        categories: "/api/v1/categories",
        category: "/api/v1/categories/:slug_or_id",
        tags: "/api/v1/tags",
        tag: "/api/v1/tags/:id",
        user: "/api/v1/users/:id",
        collab_boards: "/api/v1/collab_boards?q=&city=&status=open|closed",
        collab_board: "/api/v1/collab_boards/:id",
        communities: "/api/v1/communities?q=",
        community: "/api/v1/communities/:id"
      }.freeze
    end
  end
end
