# frozen_string_literal: true

module Authlogic
  # Represents the credentials *in* the cookie. The value of the cookie.
  # This is primarily a data object. It doesn't interact with controllers.
  # It doesn't know about eg. cookie expiration.
  #
  # @api private
  class CookieCredentials
    # @api private
    class ParseError < RuntimeError
    end

    DELIMITER = "::"

    attr_reader :persistence_token, :record_id, :remember_me_until

    # @api private
    # @param persistence_token [String]
    # @param record_id [String, Numeric]
    # @param remember_me_until [ActiveSupport::TimeWithZone]
    def initialize(persistence_token, record_id, remember_me_until)
      @persistence_token = persistence_token
      @record_id = record_id
      @remember_me_until = remember_me_until
    end

    class << self
      # @api private
      # @raise [ParseError] if `string` cannot be parsed
      def parse(string)
        validate_string(string)
        parts = string.split(DELIMITER)
        unless (1..3).cover?(parts.length)
          raise ParseError, format("Expected 1..3 parts, got %d", parts.length)
        end
        new(parts[0], parts[1], parse_time(parts[2]))
      end

      private

      # @api private
      # @raise [ParseError] unless `value` is a String that can be split
      def validate_string(value)
        unless value.is_a?(::String)
          raise ParseError, format("Expected a String, got %s", value.class)
        end
        return if value.encoding.ascii_compatible? && value.valid_encoding?
        raise ParseError, format(
          "Expected valid bytes in an ASCII-compatible encoding, got %s%s",
          value.valid_encoding? ? "" : "invalid ",
          value.encoding
        )
      end

      # @api private
      def parse_time(string)
        return if string.nil?
        ::Time.parse(string)
      rescue ::ArgumentError, ::RangeError => e
        raise ParseError, "Found cookie, cannot parse remember_me_until: #{e}"
      end
    end

    # @api private
    def remember_me?
      !@remember_me_until.nil?
    end

    # @api private
    def to_s
      [
        @persistence_token,
        @record_id.to_s,
        @remember_me_until&.iso8601
      ].compact.join(DELIMITER)
    end
  end
end
