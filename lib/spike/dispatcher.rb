# frozen_string_literal: true

module Spike
  module Dispatcher
    module_function

    STATUS = { 200 => "OK", 400 => "Bad Request", 404 => "Not Found", 422 => "Unprocessable Entity" }.freeze

    def handle(socket, router)
      request_line = socket.gets
      return respond(socket, 400, error: "bad request") unless request_line

      _method, full_path, = request_line.split(" ")
      while (line = socket.gets) && line != "\r\n"; end # drain headers

      path, _, query = full_path.partition("?")
      action = router.match(path)
      return respond(socket, 404, error: "not found", path: path) unless action

      params  = action.query_type.new(**parse_query(query)) # coerces + validates
      result  = action.new(params).call
      payload = action.response_type.new(**result).to_h
      respond(socket, 200, payload)
    rescue => e
      respond(socket, 422, error: e.class.name, message: e.message)
    ensure
      socket.close if socket && !socket.closed?
    end

    def parse_query(query)
      query.to_s.split("&").each_with_object({}) do |pair, acc|
        k, v = pair.split("=", 2)
        next unless k
        acc[unescape(k).to_sym] = unescape(v || "")
      end
    end

    def unescape(s) = s.gsub("+", " ").gsub(/%([0-9a-fA-F]{2})/) { $1.hex.chr }

    def respond(socket, status, body_hash)
      body = JSON.generate(body_hash)
      socket.print "HTTP/1.1 #{status} #{STATUS[status]}\r\n"
      socket.print "Content-Type: application/json\r\n"
      socket.print "Content-Length: #{body.bytesize}\r\n"
      socket.print "Connection: close\r\n\r\n"
      socket.print body
    end
  end
end
