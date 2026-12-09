module Api
  module V1
    class CommunitiesController < BaseController
      MEMBERS_PREVIEW_LIMIT = 20

      def index
        communities = Community.popular.includes(:owner)
        communities = communities.search(params[:q]) if params[:q].present?
        @communities = paginate(communities)
      end

      def show
        @community = Community.includes(:owner).find(params[:id])
        @memberships = @community.memberships.includes(:user).order(:created_at).limit(MEMBERS_PREVIEW_LIMIT)
      end
    end
  end
end
