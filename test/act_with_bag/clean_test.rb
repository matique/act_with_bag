require "test_helper"

class CleanOrder < ActiveRecord::Base
  self.table_name = "orders"

  add_to_bag :name, :name2
end

class CleanTest < ActiveSupport::TestCase
  setup do
    @order = CleanOrder.new
  end

  test "assigning nil removes an existing field" do
    @order.name = "abc"

    assert @order.bag.key?(:name)

    @order.name = nil

    assert_not @order.bag.key?(:name)
  end

  test "assigning nil to uninitialized field" do
    @order.name2 = nil

    assert_not @order.bag.key?(:name2)
  end

  test "other fields remain untouched" do
    @order.name = "Alice"
    @order.name2 = "Bob"

    @order.name = nil

    assert_nil @order.name
    assert_equal "Bob", @order.name2
  end
end
