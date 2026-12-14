# frozen_string_literal: true

module Pinnacle
  class PinnacleBaseClient
    # @param api_key [String]
    # @param base_url [String, nil]
    # @param environment [Hash[Symbol, String], nil]
    #
    # @return [void]
    def initialize(api_key:, base_url: nil, environment: Pinnacle::Environment::DEFAULT)
      @base_url = base_url
      @environment = environment

      @raw_client = Pinnacle::Internal::Http::RawClient.new(
        base_url: base_url || environment&.dig(:base),
        headers: {
          "User-Agent" => "rcs/2.0.21",
          "X-Fern-Language" => "Ruby",
          "PINNACLE-API-KEY" => api_key.to_s
        }
      )
    end

    # @return [Pinnacle::Audiences::Client]
    def audiences
      @audiences ||= Pinnacle::Audiences::Client.new(client: @raw_client, base_url: @base_url, environment: @environment)
    end

    # @return [Pinnacle::Brands::Client]
    def brands
      @brands ||= Pinnacle::Brands::Client.new(client: @raw_client, base_url: @base_url, environment: @environment)
    end

    # @return [Pinnacle::Calls::Client]
    def calls
      @calls ||= Pinnacle::Calls::Client.new(client: @raw_client, base_url: @base_url, environment: @environment)
    end

    # @return [Pinnacle::Conferences::Client]
    def conferences
      @conferences ||= Pinnacle::Conferences::Client.new(client: @raw_client, base_url: @base_url, environment: @environment)
    end

    # @return [Pinnacle::Contacts::Client]
    def contacts
      @contacts ||= Pinnacle::Contacts::Client.new(client: @raw_client, base_url: @base_url, environment: @environment)
    end

    # @return [Pinnacle::Conversations::Client]
    def conversations
      @conversations ||= Pinnacle::Conversations::Client.new(client: @raw_client, base_url: @base_url, environment: @environment)
    end

    # @return [Pinnacle::Faxes::Client]
    def faxes
      @faxes ||= Pinnacle::Faxes::Client.new(client: @raw_client, base_url: @base_url, environment: @environment)
    end

    # @return [Pinnacle::Forms::Client]
    def forms
      @forms ||= Pinnacle::Forms::Client.new(client: @raw_client, base_url: @base_url, environment: @environment)
    end

    # @return [Pinnacle::Messages::Client]
    def messages
      @messages ||= Pinnacle::Messages::Client.new(client: @raw_client, base_url: @base_url, environment: @environment)
    end

    # @return [Pinnacle::PhoneNumbers::Client]
    def phone_numbers
      @phone_numbers ||= Pinnacle::PhoneNumbers::Client.new(client: @raw_client, base_url: @base_url, environment: @environment)
    end

    # @return [Pinnacle::Rcs::Client]
    def rcs
      @rcs ||= Pinnacle::Rcs::Client.new(client: @raw_client, base_url: @base_url, environment: @environment)
    end

    # @return [Pinnacle::Webhooks::Client]
    def webhooks
      @webhooks ||= Pinnacle::Webhooks::Client.new(client: @raw_client, base_url: @base_url, environment: @environment)
    end

    # @return [Pinnacle::Campaigns::Client]
    def campaigns
      @campaigns ||= Pinnacle::Campaigns::Client.new(client: @raw_client, base_url: @base_url, environment: @environment)
    end

    # @return [Pinnacle::Network::Client]
    def network
      @network ||= Pinnacle::Network::Client.new(client: @raw_client, base_url: @base_url, environment: @environment)
    end

    # @return [Pinnacle::Status::Client]
    def status
      @status ||= Pinnacle::Status::Client.new(client: @raw_client, base_url: @base_url, environment: @environment)
    end

    # @return [Pinnacle::Tools::Client]
    def tools
      @tools ||= Pinnacle::Tools::Client.new(client: @raw_client, base_url: @base_url, environment: @environment)
    end
  end
end
