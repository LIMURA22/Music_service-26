json.data @categories do |category|
  json.partial! "api/v1/categories/category", category: category, posts_counts: @posts_counts
  json.children category.children do |child|
    json.partial! "api/v1/categories/category", category: child, posts_counts: @posts_counts
  end
end
