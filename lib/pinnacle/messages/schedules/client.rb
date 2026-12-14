# frozen_string_literal: true

module Pinnacle
  module Messages
    module Schedules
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

        # List all scheduled messages with optional filtering and pagination. Results are sorted by creation date,
        # newest first.
        #
        # @param request_options [Hash]
        # @param params [Pinnacle::Messages::Schedules::Types::ListScheduledMessagesParams]
        # @option request_options [String] :base_url
        # @option request_options [Hash{String => Object}] :additional_headers
        # @option request_options [Hash{String => Object}] :additional_query_parameters
        # @option request_options [Hash{String => Object}] :additional_body_parameters
        # @option request_options [Integer] :timeout_in_seconds
        #
        # @return [Pinnacle::Types::ListScheduledMessagesResponse]
        def list(request_options: {}, **params)
          params = Pinnacle::Internal::Types::Utils.normalize_keys(params)
          request = Pinnacle::Internal::JSON::Request.new(
            base_url: request_options[:base_url] || @base_url || @environment&.dig(:base),
            method: "POST",
            path: "messages/schedules/list",
            body: Pinnacle::Messages::Schedules::Types::ListScheduledMessagesParams.new(params).to_h,
            request_options: request_options
          )
          begin
            response = @client.send(request)
          rescue Net::HTTPRequestTimeout
            raise Pinnacle::Errors::TimeoutError
          end
          code = response.code.to_i
          if code.between?(200, 299)
            Pinnacle::Types::ListScheduledMessagesResponse.load(response.body)
          else
            error_class = Pinnacle::Errors::ResponseError.subclass_for_code(code)
            raise error_class.new(response.body, code: code)
          end
        end
      end
    end
  end
end
