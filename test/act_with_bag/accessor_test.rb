require "test_helper"

class AccessorOrder < ActiveRecord::Base
  self.table_name = "orders"

  add_to_bag :category
end

class AccessorTest < ActiveSupport::TestCase
  setup do
    @order = AccessorOrder.new
  end

  test "does not overwrite an existing database column" do
    assert_respond_to @order, :category

    @order.category = "abc"

    assert_not @order.bag.key?(:category)
  end

  test "ignores direct bag assignment" do
    @order.category = "abc"
    original = @order.bag.dup

    @order.bag = {category: "bad"}

    assert_equal original, @order.bag
  end
end
