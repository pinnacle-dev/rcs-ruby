# frozen_string_literal: true

module Pinnacle
  module Network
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

      # @return [Pinnacle::SimSwap::Client]
      def sim_swap
        @sim_swap ||= Pinnacle::Network::SimSwap::Client.new(client: @client, base_url: @base_url, environment: @environment)
      end

      # @return [Pinnacle::SubscriberMatch::Client]
      def subscriber_match
        @subscriber_match ||= Pinnacle::Network::SubscriberMatch::Client.new(client: @client, base_url: @base_url, environment: @environment)
      end

      # @return [Pinnacle::SilentAuth::Client]
      def silent_auth
        @silent_auth ||= Pinnacle::Network::SilentAuth::Client.new(client: @client, base_url: @base_url, environment: @environment)
      end

      # @return [Pinnacle::Requests::Client]
      def requests
        @requests ||= Pinnacle::Network::Requests::Client.new(client: @client, base_url: @base_url, environment: @environment)
      end
    end
  end
end
