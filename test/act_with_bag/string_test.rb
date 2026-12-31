require "test_helper"

class StringOrder < ActiveRecord::Base
  self.table_name = "orders"

  add_to_bag string: :string
end

class StringTest < ActiveSupport::TestCase
  setup do
    @order = StringOrder.new
  end

  test "converts boolean values to strings" do
    @order.string = false

    assert_equal "false", @order.string

    @order.string = true

    assert_equal "true", @order.string
  end

  test "converts numeric values to strings" do
    @order.string = 123

    assert_equal "123", @order.string
  end

  test "nil removes the field" do
    @order.string = "abc"
    @order.string = nil

    assert_nil @order.string
    assert_not @order.bag.key?(:string)
  end
end
