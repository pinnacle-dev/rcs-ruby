# frozen_string_literal: true

module Pinnacle
  module Campaigns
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

      # @return [Pinnacle::Dlc::Client]
      def dlc
        @dlc ||= Pinnacle::Campaigns::Dlc::Client.new(client: @client, base_url: @base_url, environment: @environment)
      end

      # @return [Pinnacle::TollFree::Client]
      def toll_free
        @toll_free ||= Pinnacle::Campaigns::TollFree::Client.new(client: @client, base_url: @base_url, environment: @environment)
      end

      # @return [Pinnacle::Rcs::Client]
      def rcs
        @rcs ||= Pinnacle::Campaigns::Rcs::Client.new(client: @client, base_url: @base_url, environment: @environment)
      end
    end
  end
end
