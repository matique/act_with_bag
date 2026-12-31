require "test_helper"

class BooleanOrder < ActiveRecord::Base
  self.table_name = "orders"

  add_to_bag flag: :boolean
end

class BooleanTest < ActiveSupport::TestCase
  setup do
    @order = BooleanOrder.new
  end

  test "uninitialized boolean returns false" do
    assert_equal false, @order.flag
    assert_not @order.bag.key?(:flag)
  end

  test "converts boolean values" do
    {
      [true, "true", 1, "1"] => true,
      [false, "false", 0, "0", nil] => false
    }.each do |values, expected|
      values.each do |value|
        @order.flag = value

        assert_equal expected, @order.flag
        assert_equal expected, @order.flag?
        assert_equal expected, @order.bag.key?(:flag)
      end
    end
  end

  test "unrecognized boolean strings return false" do
    @order.flag = "invalid"

    assert_equal false, @order.flag
  end

  test "reassigning false removes previously stored value" do
    @order.flag = true
    @order.flag = false

    assert_not @order.bag.key?(:flag)
    assert_equal false, @order.flag
  end

  test "boolean survives persistence" do
    @order.flag = true
    @order.save!

    reloaded = BooleanOrder.find(@order.id)

    assert_equal true, reloaded.flag
  end

  test "false boolean remains absent after persistence" do
    @order.flag = true
    @order.flag = false
    @order.save!

    reloaded = BooleanOrder.find(@order.id)

    assert_equal false, reloaded.flag
    assert_not reloaded.bag.key?(:flag)
  end
end
