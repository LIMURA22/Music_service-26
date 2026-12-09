class PagesController < ApplicationController
  def promo
    @latest_posts = Post.approved.includes(:user, :category, :tags).order(created_at: :desc).limit(3)
  end

  def about
    @numbers = {
      posts: Post.approved.count,
      musicians: User.count,
      communities: Community.count,
      collabs: CollabBoard.opened.count
    }
  end

  def developers
  end
end
