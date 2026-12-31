require "test_helper"

class TypeOrder < ActiveRecord::Base
  self.table_name = "orders"

  add_to_bag(
    :field,
    i: :integer,
    f: :float
  )
end

class TypeTest < ActiveSupport::TestCase
  setup do
    @order = TypeOrder.new
  end

  test "supports miscellaneous YAML values" do
    [
      123,
      2.3,
      "abc",
      nil,
      {a: 1},
      [1, 2]
    ].each do |value|
      assert_roundtrip(:field, value)
    end
  end

  test "supports Time and Date" do
    [
      Time.utc(2026, 2, 3, 12, 30, 0),
      Date.new(2026, 2, 3)
    ].each do |value|
      assert_roundtrip(:field, value)
    end
  end

  test "supports nested hashes and arrays" do
    value = {
      colors: ["red", "yellow"],
      settings: {
        enabled: true,
        quantity: 123
      }
    }

    assert_roundtrip(:field, value)
  end

  test "supports empty hashes" do
    assert_roundtrip(:field, {})
  end

  test "supports empty arrays" do
    assert_roundtrip(:field, [])
  end

  test "converts integer values" do
    @order.i = "123"

    assert_equal 123, @order.i
    assert_kind_of Integer, @order.i
  end

  test "converts float values" do
    @order.f = "1.23"

    assert_equal 1.23, @order.f
    assert_kind_of Float, @order.f
  end

  private

  def assert_roundtrip(attribute, value)
    @order.public_send("#{attribute}=", value)

    actual = @order.public_send(attribute)

    assert_value value, actual

    @order.save!

    reloaded = TypeOrder.find(@order.id)
    actual = reloaded.public_send(attribute)

    assert_value value, actual
  end

  def assert_value(expected, actual)
    if expected.nil?
      assert_nil actual
    else
      assert_equal expected, actual
    end
  end
end
