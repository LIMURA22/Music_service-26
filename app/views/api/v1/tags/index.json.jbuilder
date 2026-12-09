json.data @tags do |tag|
  json.partial! "api/v1/tags/tag", tag: tag, posts_counts: @posts_counts
end
