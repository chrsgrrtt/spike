# frozen_string_literal: true

module Spike
  class Server
    def initialize(router) = (@router = router)

    # router is already Ractor-shareable (frozen) by the time we get here.
    def start(port:, worker_count:)
      server = TCPServer.new(port)

      pool = worker_count.times.map do |i|
        Ractor.new(@router, name: "worker-#{i}") do |router|
          loop { Spike::Dispatcher.handle(Ractor.receive, router) }
        end
      end

      puts "listening on http://localhost:#{port} (#{worker_count} ractor workers)"

      n = 0
      loop do
        socket = server.accept
        pool[n % pool.size].send(socket, move: true)
        n += 1
      end
    end
  end
end
