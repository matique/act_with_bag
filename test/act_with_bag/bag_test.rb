require "test_helper"

class BagOrder < ActiveRecord::Base
  self.table_name = "orders"

  add_to_bag(
    :field,
    flag: :boolean,
    at: :date
  )
end

class BagTest < ActiveSupport::TestCase
  setup do
    @order = BagOrder.new
  end

  test "has a bag" do
    assert_respond_to @order, :bag
  end

  test "has getters and setters" do
    [:field, :flag, :at].each do |attribute|
      assert_respond_to @order, attribute
      assert_respond_to @order, :"#{attribute}="
    end

    assert_respond_to @order, :flag?
  end

  test "stores and retrieves a string" do
    @order.field = "abc"

    assert_equal "abc", @order.field
  end

  test "stores and retrieves a date" do
    value = Date.today

    @order.at = value

    assert_equal value, @order.at
  end

  test "direct bag assignment is ignored" do
    @order.field = "abc"

    original = @order.bag.dup

    @order.bag = "bad thing"

    assert_equal original, @order.bag
    assert_equal "abc", @order.field
  end

  test "merge converts date parameters" do
    params = {
      bag_order: {
        "at(1i)" => "2026",
        "at(2i)" => "2",
        "at(3i)" => "3"
      }
    }

    result = BagOrder.merge({}, params)

    assert_equal Date.new(2026, 2, 3), result[:bag_order][:at]
  end

  test "merge handles incomplete dates" do
    params = {
      bag_order: {
        "at(1i)" => "2026",
        "at(2i)" => "2"
      }
    }

    result = BagOrder.merge({}, params)

    assert_nil result[:bag_order][:at]
  end

  test "merge handles invalid dates" do
    params = {
      bag_order: {
        "at(1i)" => "2026",
        "at(2i)" => "13",
        "at(3i)" => "3"
      }
    }

    result = BagOrder.merge({}, params)

    assert_nil result[:bag_order][:at]
  end
end
