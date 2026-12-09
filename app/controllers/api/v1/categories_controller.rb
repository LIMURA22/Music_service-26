module Api
  module V1
    class CategoriesController < BaseController
      before_action :load_posts_counts

      def index
        @categories = Category.roots.ordered.includes(:children)
      end

      def show
        @category = Category.includes(:parent, :children).find_by_slug_or_id!(params[:id])
      end

      private

      def load_posts_counts
        @posts_counts = Post.approved.group(:category_id).count
      end
    end
  end
end
