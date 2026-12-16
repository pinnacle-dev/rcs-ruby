# frozen_string_literal: true

module Pinnacle
  module Status
    class Client
      # @param client [Pinnacle::Internal::Http::RawClient]
      # @param base_url [String, nil]
      # @param environment [Hash[Symbol, String], nil]
      #
      # @return [void]
      def initialize(client:, base_url: nil, environment: nil)
        @client = client
        @base_url = base_url
        @environment = environment
      end

      # @return [Pinnacle::Get::Client]
      def get
        @get ||= Pinnacle::Status::Get::Client.new(client: @client, base_url: @base_url, environment: @environment)
      end
    end
  end
end
