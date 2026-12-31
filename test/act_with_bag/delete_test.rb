require "test_helper"

class DeleteOrder < ActiveRecord::Base
  self.table_name = "orders"

  add_to_bag :aa, :bb, :cc

  delete_from_bag :bb
end

class DeleteTest < ActiveSupport::TestCase
  setup do
    @order = DeleteOrder.new
  end

  test "deletes a field before saving" do
    @order.aa = "aa"
    @order.bb = "bb"
    @order.cc = "cc"

    @order.save!

    assert_equal "aa", @order.aa
    assert_nil @order.bb
    assert_equal "cc", @order.cc
  end

  test "deletion survives reload" do
    @order.bb = "bb"
    @order.save!

    reloaded = DeleteOrder.find(@order.id)

    assert_nil reloaded.bb
  end
end
