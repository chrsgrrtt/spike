# frozen_string_literal: true

Spike::Application.routes do |r|
  r.get "/users", ListUsersAction
end
