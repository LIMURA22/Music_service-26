module Api
  module V1
    class PostsController < BaseController
      def index
        posts = PostsQuery.new(params).call.includes(:user, :tags, category: :parent)
        @posts = paginate(posts)
      end

      def show
        @post = Post.approved.includes(:user, :tags, category: :parent).find(params[:id])
        @post.register_view!
        @comments = @post.comments.roots.order(:created_at)
                         .includes(:user, replies: :user)
      end
    end
  end
end
