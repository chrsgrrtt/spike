# frozen_string_literal: true

module Spike
  class Router
    def initialize = (@routes = {})
    def draw = (yield self; self)
    def get(path, action) = (@routes[path] = action)
    def match(path) = @routes[path]
    def each(&block) = @routes.each(&block)
    def finalize! = (@routes.freeze; self)
  end
end
