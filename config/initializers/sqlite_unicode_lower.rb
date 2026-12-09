ActiveSupport.on_load(:active_record_sqlite3adapter) do
  prepend(Module.new do
    def configure_connection
      super
      @raw_connection.create_function("unicode_lower", 1) do |function, value|
        function.result = value&.to_s&.downcase
      end
    end
  end)
end
