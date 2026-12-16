# frozen_string_literal: true

module Pinnacle
  module Messages
    module Blast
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

        # Send an SMS message to all contacts in an audience. <br>
        #
        # Messages are distributed evenly across the provided sender phone numbers. <br>
        #
        # Use the optional `schedule` parameter in `options` to schedule the blast for future delivery. When scheduled,
        # the response will contain a `scheduleId` instead of blast details.
        #
        # @param request_options [Hash]
        # @param params [Pinnacle::Messages::Blast::Types::BlastSms]
        # @option request_options [String] :base_url
        # @option request_options [Hash{String => Object}] :additional_headers
        # @option request_options [Hash{String => Object}] :additional_query_parameters
        # @option request_options [Hash{String => Object}] :additional_body_parameters
        # @option request_options [Integer] :timeout_in_seconds
        #
        # @return [Pinnacle::Messages::Blast::Types::BlastSmsResponse]
        def sms(request_options: {}, **params)
          params = Pinnacle::Internal::Types::Utils.normalize_keys(params)
          request = Pinnacle::Internal::JSON::Request.new(
            base_url: request_options[:base_url] || @base_url || @environment&.dig(:base),
            method: "POST",
            path: "messages/blast/sms",
            body: Pinnacle::Messages::Blast::Types::BlastSms.new(params).to_h,
            request_options: request_options
          )
          begin
            response = @client.send(request)
          rescue Net::HTTPRequestTimeout
            raise Pinnacle::Errors::TimeoutError
          end
          code = response.code.to_i
          if code.between?(200, 299)
            Pinnacle::Messages::Blast::Types::BlastSmsResponse.load(response.body)
          else
            error_class = Pinnacle::Errors::ResponseError.subclass_for_code(code)
            raise error_class.new(response.body, code: code)
          end
        end

        # Send an MMS message to all contacts in an audience. <br>
        #
        # Messages are distributed evenly across the provided sender phone numbers. <br>
        #
        # Use the optional `schedule` parameter in `options` to schedule the blast for future delivery. When scheduled,
        # the response will contain a `scheduleId` instead of blast details.
        #
        # @param request_options [Hash]
        # @param params [Pinnacle::Messages::Blast::Types::BlastMms]
        # @option request_options [String] :base_url
        # @option request_options [Hash{String => Object}] :additional_headers
        # @option request_options [Hash{String => Object}] :additional_query_parameters
        # @option request_options [Hash{String => Object}] :additional_body_parameters
        # @option request_options [Integer] :timeout_in_seconds
        #
        # @return [Pinnacle::Messages::Blast::Types::BlastMmsResponse]
        def mms(request_options: {}, **params)
          params = Pinnacle::Internal::Types::Utils.normalize_keys(params)
          request = Pinnacle::Internal::JSON::Request.new(
            base_url: request_options[:base_url] || @base_url || @environment&.dig(:base),
            method: "POST",
            path: "messages/blast/mms",
            body: Pinnacle::Messages::Blast::Types::BlastMms.new(params).to_h,
            request_options: request_options
          )
          begin
            response = @client.send(request)
          rescue Net::HTTPRequestTimeout
            raise Pinnacle::Errors::TimeoutError
          end
          code = response.code.to_i
          if code.between?(200, 299)
            Pinnacle::Messages::Blast::Types::BlastMmsResponse.load(response.body)
          else
            error_class = Pinnacle::Errors::ResponseError.subclass_for_code(code)
            raise error_class.new(response.body, code: code)
          end
        end

        # Send an RCS message to all contacts in an audience. <br>
        #
        # Messages are distributed evenly across the provided RCS agents for load balancing. Requires active RCS agents
        # and recipient devices that support RCS Business Messaging. <br>
        #
        # Use the optional `schedule` parameter in `options` to schedule the blast for future delivery. When scheduled,
        # the response will contain a `scheduleId` instead of blast details.
        #
        # @param request_options [Hash]
        # @param params [Pinnacle::Messages::Blast::Types::BlastRcs]
        # @option request_options [String] :base_url
        # @option request_options [Hash{String => Object}] :additional_headers
        # @option request_options [Hash{String => Object}] :additional_query_parameters
        # @option request_options [Hash{String => Object}] :additional_body_parameters
        # @option request_options [Integer] :timeout_in_seconds
        #
        # @return [Pinnacle::Messages::Blast::Types::BlastRcsResponse]
        def rcs(request_options: {}, **params)
          params = Pinnacle::Internal::Types::Utils.normalize_keys(params)
          request = Pinnacle::Internal::JSON::Request.new(
            base_url: request_options[:base_url] || @base_url || @environment&.dig(:base),
            method: "POST",
            path: "messages/blast/rcs",
            body: Pinnacle::Messages::Blast::Types::BlastRcs.new(params).to_h,
            request_options: request_options
          )
          begin
            response = @client.send(request)
          rescue Net::HTTPRequestTimeout
            raise Pinnacle::Errors::TimeoutError
          end
          code = response.code.to_i
          if code.between?(200, 299)
            Pinnacle::Messages::Blast::Types::BlastRcsResponse.load(response.body)
          else
            error_class = Pinnacle::Errors::ResponseError.subclass_for_code(code)
            raise error_class.new(response.body, code: code)
          end
        end
      end
    end
  end
end
