# frozen_string_literal: true

require "test_helper"

module Authlogic
  class CookieCredentialsTest < ActiveSupport::TestCase
    UNPARSEABLE = {
      "no parts" => "",
      "more than three parts" => "a::b::c::d",
      "a third part that is not a time" => "token::1::never",
      "a format directive in the third part" => "token::1::%",
      "a number too large for Time in the third part" => "token::1::9999999999:00",
      "bytes that are not valid UTF-8" => (+"token::1::\xFF").force_encoding(Encoding::UTF_8),
      "an encoding that is not ASCII-compatible" => "token::1".encode(Encoding::UTF_16LE),
      "an Array" => %w[token 1],
      "an Integer" => 1
    }.freeze

    def test_parse
      credentials = CookieCredentials.parse("token::1")
      assert_equal "token", credentials.persistence_token
      assert_equal "1", credentials.record_id
      assert_nil credentials.remember_me_until
    end

    def test_parse_with_remember_me_until
      credentials = CookieCredentials.parse("token::1::2030-01-01T00:00:00Z")
      assert_equal Time.utc(2030), credentials.remember_me_until
    end

    def test_parse_raises_parse_error_on_unparseable_values
      UNPARSEABLE.each do |description, value|
        assert_raises(CookieCredentials::ParseError, description) do
          CookieCredentials.parse(value)
        end
      end
    end
  end
end
