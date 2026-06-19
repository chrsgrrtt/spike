# frozen_string_literal: true

module Spike
  class Action
    class ExpectsCollector
      def query(type) = (@query_type = type)
      def query_type  = @query_type
    end

    @registry = []
    class << self
      attr_reader :registry
    end

    def self.inherited(subclass)
      super
      Action.registry << subclass
    end

    def self.expects
      collector = ExpectsCollector.new
      yield collector
      @query_type = collector.query_type
    end

    def self.responds_with(type) = (@response_type = type)
    def self.query_type    = @query_type
    def self.response_type = @response_type
    def self.finalize!     = freeze

    def initialize(params) = (@params = params)
    attr_reader :params
  end
end
