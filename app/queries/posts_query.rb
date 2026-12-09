class PostsQuery
  class InvalidFilter < StandardError; end

  def initialize(params, relation: Post.approved)
    @params = params
    @relation = relation
  end

  def call
    scope = @relation
    scope = by_category(scope)
    scope = by_tag(scope)
    scope = by_type(scope)
    scope = scope.where(user_id: @params[:author]) if @params[:author].present?
    scope = scope.where(community_id: @params[:community]) if @params[:community].present?
    scope = scope.search(@params[:q]) if @params[:q].present?
    scope.sorted_by(@params[:sort])
  end

  private

  def by_category(scope)
    return scope if @params[:category].blank?

    scope.in_category(Category.find_by_slug_or_id!(@params[:category]))
  end

  def by_tag(scope)
    return scope if @params[:tag].blank?

    scope.tagged_with(@params[:tag].to_s.downcase)
  end

  def by_type(scope)
    return scope if @params[:type].blank?
    unless Post::POST_TYPES.include?(@params[:type])
      raise InvalidFilter, "Неизвестный тип поста «#{@params[:type]}». Доступны: #{Post::POST_TYPES.join(', ')}"
    end

    scope.of_type(@params[:type])
  end
end
