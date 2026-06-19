# frozen_string_literal: true

module Spike
  class Application
    class << self
      def instance = (@instance ||= new)
      def routes(&block) = instance.router.draw(&block)
      def run(**opts) = instance.run(**opts)
    end

    attr_reader :router

    def initialize = (@router = Router.new)

    # BOOT: freeze every registered type, action, the router, and the
    # dispatcher BEFORE any worker Ractor is spawned. After this, workers only
    # ever read shareable (frozen) metadata.
    def boot
      Spike::Type.registry.each(&:finalize!)
      Action.registry.each(&:finalize!)
      @router.finalize!
      Dispatcher.freeze
      @shareable_router = Ractor.make_shareable(@router)
      self
    end

    def run(port: 9292, worker_count: 3)
      boot
      Server.new(@shareable_router).start(port:, worker_count:)
    end
  end
end
