require "test_helper"

class StiUser < ActiveRecord::Base
  self.table_name = "users"

  add_to_bag :name
  add_to_bag birthday: :date
end

class StiAdministrator < StiUser
  add_to_bag :key, retired_at: :date
end

class StiTest < ActiveSupport::TestCase
  setup do
    @user = StiUser.new
    @admin = StiAdministrator.new
  end

  test "maintains STI inheritance" do
    assert_kind_of StiUser, @user
    assert_kind_of StiAdministrator, @admin
  end

  test "sets STI type correctly" do
    assert_nil @user.type
    assert_equal "StiAdministrator", @admin.type
  end

  test "both models have a bag" do
    assert_respond_to @user, :bag
    assert_respond_to @admin, :bag
  end

  test "inherits parent accessors" do
    assert_respond_to @admin, :name
    assert_respond_to @admin, :name=
  end

  test "child has its own accessors" do
    assert_respond_to @admin, :key
    assert_respond_to @admin, :key=
  end

  test "parent does not have child accessors" do
    assert_not_respond_to @user, :key
    assert_not_respond_to @user, :key=
  end

  test "parent and child attributes survive persistence" do
    @admin.name = "Alice"
    @admin.key = "secret"

    @admin.save!

    reloaded = StiAdministrator.find(@admin.id)

    assert_equal "Alice", reloaded.name
    assert_equal "secret", reloaded.key
  end

  test "child merge handles inherited date attributes" do
    params = {
      sti_administrator: {
        "birthday(1i)" => "1990",
        "birthday(2i)" => "5",
        "birthday(3i)" => "12"
      }
    }

    result = StiAdministrator.merge({}, params)

    assert_equal Date.new(1990, 5, 12),
      result[:sti_administrator][:birthday]
  end

  test "child merge handles inherited and own date attributes" do
    params = {
      sti_administrator: {
        "birthday(1i)" => "1990",
        "birthday(2i)" => "5",
        "birthday(3i)" => "12",
        "retired_at(1i)" => "2026",
        "retired_at(2i)" => "2",
        "retired_at(3i)" => "3"
      }
    }

    result = StiAdministrator.merge({}, params)

    attributes = result[:sti_administrator]

    assert_equal Date.new(1990, 5, 12), attributes[:birthday]
    assert_equal Date.new(2026, 2, 3), attributes[:retired_at]
  end
end
