# frozen_string_literal: true

require "stringio"
require "protocol/http1/connection"

describe "RFC 9112 §4 response status-line parsing" do
	it "raises ProtocolError instead of TypeError when status code is missing" do
		connection = Protocol::HTTP1::Connection.new(StringIO.new("HTTP/1.1\r\n\r\n"), state: :half_closed_local)
		expect{connection.read_response("GET")}.to raise_exception(Protocol::HTTP1::Error)
	end

	it "raises ProtocolError instead of ArgumentError on non-numeric status code" do
		connection = Protocol::HTTP1::Connection.new(StringIO.new("HTTP/1.1 abc OK\r\n\r\n"), state: :half_closed_local)
		expect{connection.read_response("GET")}.to raise_exception(Protocol::HTTP1::Error)
	end

	it "does not parse leading-zero status codes as octal" do
		connection = Protocol::HTTP1::Connection.new(StringIO.new("HTTP/1.1 010 OK\r\nContent-Length: 0\r\n\r\n"), state: :half_closed_local)
		version, status, reason = connection.read_response("GET")
		expect(version).to be == "HTTP/1.1"
		expect(status).to be == 10
		expect(reason).to be == "OK"
	end

	it "rejects invalid HTTP version and negative/underscored status codes" do
		["NOTHTTP 200 OK\r\n\r\n", "HTTP/1.1 -200 OK\r\n\r\n", "HTTP/1.1 200_0 OK\r\n\r\n"].each do |raw|
			connection = Protocol::HTTP1::Connection.new(StringIO.new(raw), state: :half_closed_local)
			expect{connection.read_response("GET")}.to raise_exception(Protocol::HTTP1::Error)
		end
	end
end
