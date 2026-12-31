class ActiveRecord::Base
  class << self
    def add_to_bag(*baglets)
      serialize :bag, type: Hash, coder: YAML

      # Bag attributes should be changed through their accessors.
      unless instance_methods(false).include?(:bag=)
        define_method(:bag=) { |_value| }
      end

      @baggies_date ||= {}

      baglets.each do |baglet|
        if baglet.is_a?(Hash)
          baglet.each do |baggie, type|
            add_accessor(baggie, type)
          end
        else
          add_accessor(baglet, :field)
        end
      end
    end

    def delete_from_bag(*baglets)
      keys = baglets.flat_map do |baglet|
        baglet.is_a?(Hash) ? baglet.keys : baglet
      end.map(&:to_sym)

      before_save do
        current_bag = self[:bag]

        if current_bag.is_a?(Hash)
          keys.each { |key| current_bag.delete(key) }
        end
      end
    end

    def merge(_bag, params)
      attributes = params[to_s.underscore.to_sym]

      return params unless attributes

      date_baggies.each do |baggie|
        components = (1..3).map do |index|
          attributes.delete("#{baggie}(#{index}i)")
        end

        next if components.all?(&:nil?)

        attributes[baggie] = parse_date(components)
      end

      params
    end

    protected

    def accessor_present?(accessor)
      method_defined?(accessor) ||
        private_method_defined?(accessor) ||
        protected_method_defined?(accessor) ||
        (
          respond_to?(:attribute_names) &&
          attribute_names.include?(accessor.to_s)
        )
    end

    def date_baggies
      inherited =
        if superclass.respond_to?(:date_baggies, true)
          superclass.send(:date_baggies)
        else
          []
        end

      (inherited + (@baggies_date || {}).keys).uniq
    end

    def parse_date(components)
      return nil unless components.all? { |part| part.to_s.match?(/\A\d+\z/) }

      Date.new(*components.map { |part| Integer(part, 10) })
    rescue ArgumentError, TypeError
      nil
    end

    def add_accessor(baggie, type)
      accessor = baggie.to_s
      return if accessor_present?(accessor)

      key = baggie.to_sym
      type = type.to_sym

      @baggies_date ||= {}
      @baggies_date[key] = type if type == :date

      define_method(accessor) do
        value = self[:bag]&.[](key)

        if type == :boolean
          case value
          when true, false
            value
          when nil
            false
          else
            value.to_i != 0
          end
        else
          value
        end
      end

      define_method("#{accessor}=") do |value|
        current_bag = self[:bag]

        if type == :boolean
          if [false, "false", 0, "0", nil].include?(value)
            current_bag&.delete(key)
            return
          end

          stored_value = (value == "true") || value
        else
          if value.nil?
            current_bag&.delete(key)
            return
          end

          stored_value =
            case type
            when :integer then value.to_i
            when :float  then value.to_f
            when :string then value.to_s
            else value
            end
        end

        unless current_bag.is_a?(Hash)
          self[:bag] = {}
          current_bag = self[:bag]
        end

        current_bag[key] = stored_value
      end

      define_method("#{accessor}?") do
        public_send(accessor)
      end if type == :boolean
    end
  end
end
