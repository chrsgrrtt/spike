# frozen_string_literal: true

class ListUsersAction < Spike::Action
  expects do |req|
    req.query QueryParams
  end

  responds_with UserListPayload

  def call
    users = [
      { id: "1", first_name: "Test", last_name: "One", email: "testone@test.com" },
      { id: "2", first_name: "Test",  last_name: "Two",   email: "testtwo@test.com" }
    ]

    {
      limit: params.limit,
      offset: params.offset,
      search_term: params.search_term,
      total: users.count,
      results: users
    }
  end
end
