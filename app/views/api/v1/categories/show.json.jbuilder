json.data do
  json.partial! "api/v1/categories/category", category: @category, posts_counts: @posts_counts

  json.parent do
    if @category.parent
      json.partial! "api/v1/categories/category", category: @category.parent, posts_counts: @posts_counts
    else
      json.nil!
    end
  end

  json.children @category.children do |child|
    json.partial! "api/v1/categories/category", category: child, posts_counts: @posts_counts
  end
end
