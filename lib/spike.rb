# frozen_string_literal: true
# Framework entrypoint: pull in the pieces in dependency order.

Warning[:experimental] = false # silence the "Ractor is experimental" notice

require "socket"
require "json"

require_relative "spike/type"
require_relative "spike/action"
require_relative "spike/router"
require_relative "spike/dispatcher"
require_relative "spike/server"
require_relative "spike/application"
