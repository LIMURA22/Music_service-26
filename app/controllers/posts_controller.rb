class PostsController < ApplicationController
  PER_PAGE = 12

  before_action :authenticate_user!
  before_action :set_post, only: [ :show, :edit, :update, :destroy ]

  def index
    authorize! :read, Post
    @filters = params.permit(:q, :category, :tag, :type, :sort).to_h.symbolize_keys.compact_blank
    scope = PostsQuery.new(@filters).call.includes(:user, :category, :tags)
    @total = scope.count
    @total_pages = [ (@total.to_f / PER_PAGE).ceil, 1 ].max
    @page = params[:page].to_i.clamp(1, @total_pages)
    @posts = scope.offset((@page - 1) * PER_PAGE).limit(PER_PAGE)
    @categories = Category.roots.ordered.includes(children: :children)
    @current_category = Category.find_by(slug: @filters[:category]) if @filters[:category]
    @popular_tags = Tag.joins(:posts).merge(Post.approved).group("tags.id")
                       .order(Arel.sql("COUNT(posts.id) DESC")).limit(12)
                       .select("tags.*, COUNT(posts.id) AS posts_total")
  rescue PostsQuery::InvalidFilter, ActiveRecord::RecordNotFound => e
    redirect_to posts_path, alert: e.message
  end

  def my_posts
    authorize! :read, Post
    @posts = current_user.posts.includes(:category, :tags).order(created_at: :desc)
    @counts = current_user.posts.group(:status).count
  end

  def show
    authorize! :read, @post
    @post.register_view! if @post.approved?
    @related = Post.approved.where(category_id: @post.category_id).where.not(id: @post.id)
                   .includes(:user, :category, :tags).order(likes_count: :desc).limit(3)
  end

  def new
    authorize! :create, Post
    @post = Post.new(post_type: params[:type].presence_in(Post::POST_TYPES) || "article")
  end

  def create
    authorize! :create, Post
    @post = current_user.posts.build(post_params)

    if current_user.admin?
      @post.status = "approved"
      notice = "Пост опубликован."
    else
      @post.status = "pending"
      notice = "Спасибо! Пост отправлен на модерацию."
    end

    if @post.save
      redirect_to @post, notice: notice
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize! :update, @post
  end

  def update
    authorize! :update, @post
    if @post.update(post_params)
      unless current_user.admin?
        @post.update(status: "pending")
      end
      notice = current_user.admin? ? "Пост обновлён." : "Изменения отправлены на модерацию."
      redirect_to @post, notice: notice
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize! :destroy, @post
    @post.destroy
    redirect_to posts_path, notice: "Пост удалён."
  end

  private

  def set_post
    @post = Post.find(params[:id])
  end

  def post_params
    params.expect(post: [ :title, :description, :post_image, :category_id, :community_id,
                          :post_type, :audio_file, :video_url, tag_ids: [] ])
  end
end
