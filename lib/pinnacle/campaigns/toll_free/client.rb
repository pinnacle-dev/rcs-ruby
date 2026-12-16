# frozen_string_literal: true

module Pinnacle
  module Campaigns
    module TollFree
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

        # Generate campaign details based off existing campaign and the brand it's connected to.
        #
        # @param request_options [Hash]
        # @param params [Pinnacle::Types::AutofillCampaignParams]
        # @option request_options [String] :base_url
        # @option request_options [Hash{String => Object}] :additional_headers
        # @option request_options [Hash{String => Object}] :additional_query_parameters
        # @option request_options [Hash{String => Object}] :additional_body_parameters
        # @option request_options [Integer] :timeout_in_seconds
        #
        # @return [Pinnacle::Campaigns::TollFree::Types::TollFreeAutofillResponse]
        def autofill(request_options: {}, **params)
          params = Pinnacle::Internal::Types::Utils.normalize_keys(params)
          request = Pinnacle::Internal::JSON::Request.new(
            base_url: request_options[:base_url] || @base_url || @environment&.dig(:base),
            method: "POST",
            path: "campaigns/toll-free/autofill",
            body: Pinnacle::Types::AutofillCampaignParams.new(params).to_h,
            request_options: request_options
          )
          begin
            response = @client.send(request)
          rescue Net::HTTPRequestTimeout
            raise Pinnacle::Errors::TimeoutError
          end
          code = response.code.to_i
          if code.between?(200, 299)
            Pinnacle::Campaigns::TollFree::Types::TollFreeAutofillResponse.load(response.body)
          else
            error_class = Pinnacle::Errors::ResponseError.subclass_for_code(code)
            raise error_class.new(response.body, code: code)
          end
        end

        # Retrieve Toll-Free campaign.
        #
        # @param request_options [Hash]
        # @param params [Hash]
        # @option request_options [String] :base_url
        # @option request_options [Hash{String => Object}] :additional_headers
        # @option request_options [Hash{String => Object}] :additional_query_parameters
        # @option request_options [Hash{String => Object}] :additional_body_parameters
        # @option request_options [Integer] :timeout_in_seconds
        # @option params [String] :campaign_id
        #
        # @return [Pinnacle::Types::TollFreeCampaignWithExtendedBrandAndStatus]
        def get(request_options: {}, **params)
          params = Pinnacle::Internal::Types::Utils.normalize_keys(params)
          request = Pinnacle::Internal::JSON::Request.new(
            base_url: request_options[:base_url] || @base_url || @environment&.dig(:base),
            method: "GET",
            path: "campaigns/toll-free/#{URI.encode_uri_component(params[:campaign_id].to_s)}",
            request_options: request_options
          )
          begin
            response = @client.send(request)
          rescue Net::HTTPRequestTimeout
            raise Pinnacle::Errors::TimeoutError
          end
          code = response.code.to_i
          if code.between?(200, 299)
            Pinnacle::Types::TollFreeCampaignWithExtendedBrandAndStatus.load(response.body)
          else
            error_class = Pinnacle::Errors::ResponseError.subclass_for_code(code)
            raise error_class.new(response.body, code: code)
          end
        end

        # Submit your toll-free campaign for approval and activation with carriers.
        #
        # @param request_options [Hash]
        # @param params [Hash]
        # @option request_options [String] :base_url
        # @option request_options [Hash{String => Object}] :additional_headers
        # @option request_options [Hash{String => Object}] :additional_query_parameters
        # @option request_options [Hash{String => Object}] :additional_body_parameters
        # @option request_options [Integer] :timeout_in_seconds
        # @option params [String] :campaign_id
        #
        # @return [Pinnacle::Types::CampaignSubmissionResult]
        def submit(request_options: {}, **params)
          params = Pinnacle::Internal::Types::Utils.normalize_keys(params)
          request = Pinnacle::Internal::JSON::Request.new(
            base_url: request_options[:base_url] || @base_url || @environment&.dig(:base),
            method: "POST",
            path: "campaigns/toll-free/submit/#{URI.encode_uri_component(params[:campaign_id].to_s)}",
            request_options: request_options
          )
          begin
            response = @client.send(request)
          rescue Net::HTTPRequestTimeout
            raise Pinnacle::Errors::TimeoutError
          end
          code = response.code.to_i
          if code.between?(200, 299)
            Pinnacle::Types::CampaignSubmissionResult.load(response.body)
          else
            error_class = Pinnacle::Errors::ResponseError.subclass_for_code(code)
            raise error_class.new(response.body, code: code)
          end
        end

        # Create a new toll-free campaign or update an existing one.
        #
        # <Note>
        # **To create a new campaign:** Omit `campaignId` — one will be generated automatically.
        #
        # **Before you start:** Create a [brand](/api-reference/brands/upsert) first — you'll need its `id` for the
        # [`brand`](#request-body.applicationjson.body.brand) field.
        #
        # All fields are **required** unless specified otherwise, and will be validated when
        # [submitted](/api-reference/campaigns/toll-free/submit).
        #
        # **See the response for example values for each field.**
        # </Note>
        #
        # @param request_options [Hash]
        # @param params [Pinnacle::Campaigns::TollFree::Types::UpsertTollFreeCampaignParams]
        # @option request_options [String] :base_url
        # @option request_options [Hash{String => Object}] :additional_headers
        # @option request_options [Hash{String => Object}] :additional_query_parameters
        # @option request_options [Hash{String => Object}] :additional_body_parameters
        # @option request_options [Integer] :timeout_in_seconds
        #
        # @return [Pinnacle::Types::TollFreeCampaignWithExtendedBrandAndStatus]
        def upsert(request_options: {}, **params)
          params = Pinnacle::Internal::Types::Utils.normalize_keys(params)
          request = Pinnacle::Internal::JSON::Request.new(
            base_url: request_options[:base_url] || @base_url || @environment&.dig(:base),
            method: "POST",
            path: "campaigns/toll-free",
            body: Pinnacle::Campaigns::TollFree::Types::UpsertTollFreeCampaignParams.new(params).to_h,
            request_options: request_options
          )
          begin
            response = @client.send(request)
          rescue Net::HTTPRequestTimeout
            raise Pinnacle::Errors::TimeoutError
          end
          code = response.code.to_i
          if code.between?(200, 299)
            Pinnacle::Types::TollFreeCampaignWithExtendedBrandAndStatus.load(response.body)
          else
            error_class = Pinnacle::Errors::ResponseError.subclass_for_code(code)
            raise error_class.new(response.body, code: code)
          end
        end

        # Validate your toll-free campaign configuration against carrier requirements and compliance rules.
        #
        # @param request_options [Hash]
        # @param params [Pinnacle::Types::ValidateCampaignParams]
        # @option request_options [String] :base_url
        # @option request_options [Hash{String => Object}] :additional_headers
        # @option request_options [Hash{String => Object}] :additional_query_parameters
        # @option request_options [Hash{String => Object}] :additional_body_parameters
        # @option request_options [Integer] :timeout_in_seconds
        #
        # @return [Pinnacle::Types::CampaignValidationResult]
        def validate(request_options: {}, **params)
          params = Pinnacle::Internal::Types::Utils.normalize_keys(params)
          request = Pinnacle::Internal::JSON::Request.new(
            base_url: request_options[:base_url] || @base_url || @environment&.dig(:base),
            method: "POST",
            path: "campaigns/toll-free/validate",
            body: Pinnacle::Types::ValidateCampaignParams.new(params).to_h,
            request_options: request_options
          )
          begin
            response = @client.send(request)
          rescue Net::HTTPRequestTimeout
            raise Pinnacle::Errors::TimeoutError
          end
          code = response.code.to_i
          if code.between?(200, 299)
            Pinnacle::Types::CampaignValidationResult.load(response.body)
          else
            error_class = Pinnacle::Errors::ResponseError.subclass_for_code(code)
            raise error_class.new(response.body, code: code)
          end
        end

        # List all toll-free campaigns with optional filtering and pagination. Results are sorted by creation date,
        # newest first.
        #
        # @param request_options [Hash]
        # @param params [Pinnacle::Campaigns::TollFree::Types::ListTollFreeCampaignsParams]
        # @option request_options [String] :base_url
        # @option request_options [Hash{String => Object}] :additional_headers
        # @option request_options [Hash{String => Object}] :additional_query_parameters
        # @option request_options [Hash{String => Object}] :additional_body_parameters
        # @option request_options [Integer] :timeout_in_seconds
        #
        # @return [Pinnacle::Types::ListTollFreeCampaignsResponse]
        def list(request_options: {}, **params)
          params = Pinnacle::Internal::Types::Utils.normalize_keys(params)
          request = Pinnacle::Internal::JSON::Request.new(
            base_url: request_options[:base_url] || @base_url || @environment&.dig(:base),
            method: "POST",
            path: "campaigns/toll-free/list",
            body: Pinnacle::Campaigns::TollFree::Types::ListTollFreeCampaignsParams.new(params).to_h,
            request_options: request_options
          )
          begin
            response = @client.send(request)
          rescue Net::HTTPRequestTimeout
            raise Pinnacle::Errors::TimeoutError
          end
          code = response.code.to_i
          if code.between?(200, 299)
            Pinnacle::Types::ListTollFreeCampaignsResponse.load(response.body)
          else
            error_class = Pinnacle::Errors::ResponseError.subclass_for_code(code)
            raise error_class.new(response.body, code: code)
          end
        end
      end
    end
  end
end
