require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "authenticates with the correct password" do
    user = users(:one)

    assert_same user, user.authenticate("password")
    assert_not user.authenticate("incorrect")
  end
end
