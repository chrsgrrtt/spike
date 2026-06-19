# frozen_string_literal: true
#
# Wires the framework to the app and starts the server.
#   ruby boot.rb
#   curl 'http://localhost:9292/users?limit=10&offset=0&search_term=ch'

$LOAD_PATH.unshift(File.expand_path("lib", __dir__))
require "spike"

root = __dir__
Dir[File.join(root, "app/types/*.rb")].sort.each   { |f| require f } # types first
Dir[File.join(root, "app/actions/*.rb")].sort.each { |f| require f } # actions reference types
require File.join(root, "app/routes.rb")                              # routes reference actions

Spike::Application.run if __FILE__ == $PROGRAM_NAME
