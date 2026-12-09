module CaseInsensitiveSearch
  extend ActiveSupport::Concern

  class_methods do
    def where_contains(query, *columns)
      pattern = "%#{sanitize_sql_like(query.to_s.downcase)}%"
      conditions = columns.map { |column| "#{lower_sql(column)} LIKE :pattern ESCAPE '\\'" }
      where(conditions.join(" OR "), pattern: pattern)
    end

    def where_equals_ci(column, value)
      where("#{lower_sql(column)} = :value", value: value.to_s.downcase)
    end

    def lower_sql(column)
      function = connection.adapter_name.casecmp?("SQLite") ? "unicode_lower" : "LOWER"
      "#{function}(#{column})"
    end
  end
end
