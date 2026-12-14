# frozen_string_literal: true

require "stringio"
require "protocol/http1/connection"

describe "RFC 9112 §6.3 CONNECT 2xx tunnel response" do
	it "treats any 2xx CONNECT response as a tunnel and ignores Content-Length" do
		stream = StringIO.new("HTTP/1.1 201 Created\r\nContent-Length: 5\r\n\r\nhello world")
		connection = Protocol::HTTP1::Connection.new(stream, state: :half_closed_local)

		_version, status, _reason, _headers, body = connection.read_response("CONNECT")

		expect(status).to be == 201
		expect(body).to be_a(Protocol::HTTP1::Body::Remainder)
		expect(body.join).to be == "hello world"
	end
end
