module Api
  module V1
    class TagsController < BaseController
      before_action :load_posts_counts

      def index
        @tags = Tag.ordered
      end

      def show
        @tag = Tag.find(params[:id])
      end

      private

      def load_posts_counts
        @posts_counts = PostTag.joins(:post).merge(Post.approved).group(:tag_id).count
      end
    end
  end
end
