require "test_helper"

class YamlOrder < ActiveRecord::Base
  self.table_name = "orders"

  add_to_bag :field
end

class YamlSecurityTest < ActiveSupport::TestCase
  test "persists permitted YAML values" do
    order = YamlOrder.new
    order.field = {name: "Alice", date: Date.new(2026, 2, 3)}
    order.save!

    reloaded = YamlOrder.find(order.id)

    assert_equal order.field, reloaded.field
  end

  test "rejects disallowed YAML classes" do
    yaml = "--- !ruby/object:Object {}"

    assert_raises(Psych::DisallowedClass) do
      YAML.safe_load(
        yaml,
        permitted_classes: [Symbol, Time, Date],
        aliases: false
      )
    end
  end

  test "allows permitted YAML classes" do
    value = {
      name: "Alice",
      date: Date.new(2026, 2, 3)
    }

    yaml = YAML.dump(value)

    result = YAML.safe_load(
      yaml,
      permitted_classes: [Symbol, Time, Date],
      aliases: false
    )

    assert_equal value, result
  end
end
