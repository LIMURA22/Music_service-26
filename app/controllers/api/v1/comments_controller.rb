module Api
  module V1
    class CommentsController < BaseController
      def index
        post = Post.approved.find(params[:post_id])
        comments = post.comments.roots.order(:created_at).includes(:user, replies: :user)
        @comments = paginate(comments)
      end
    end
  end
end
