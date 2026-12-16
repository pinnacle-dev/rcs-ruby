# frozen_string_literal: true

module Pinnacle
  module Tools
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

      # @return [Pinnacle::Url::Client]
      def url
        @url ||= Pinnacle::Tools::Url::Client.new(client: @client, base_url: @base_url, environment: @environment)
      end

      # @return [Pinnacle::File::Client]
      def file
        @file ||= Pinnacle::Tools::File::Client.new(client: @client, base_url: @base_url, environment: @environment)
      end

      # @return [Pinnacle::ContactCard::Client]
      def contact_card
        @contact_card ||= Pinnacle::Tools::ContactCard::Client.new(client: @client, base_url: @base_url, environment: @environment)
      end
    end
  end
end
