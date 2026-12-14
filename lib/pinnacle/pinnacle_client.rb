# frozen_string_literal: true

require_relative "wrapper/messages/client"
require_relative "wrapper/tools/file_uploader"
require_relative "wrapper/tools/client"
require_relative "wrapper/voice/client"

module Pinnacle
  # Client class that extends PinnacleBaseClient with custom methods for webhook processing and file uploads.
  class Client < PinnacleBaseClient
    # Returns an enhanced messages client with webhook processing support.
    #
    # @return [Pinnacle::Wrapper::Messages::Client]
    def messages
      @messages ||= Pinnacle::Wrapper::Messages::Client.new(client: @raw_client)
    end

    # Returns an enhanced tools client with file upload helper.
    #
    # @return [Pinnacle::Wrapper::Tools::Client]
    def tools
      @tools ||= Pinnacle::Wrapper::Tools::Client.new(client: @raw_client)
    end

    # Returns a voice client that places calls and opens their WebSocket streams.
    #
    # @return [Pinnacle::Wrapper::Voice::Client]
    def voice
      @voice ||= Pinnacle::Wrapper::Voice::Client.new(client: @raw_client, base_url: @base_url, environment: @environment)
    end
  end
end
