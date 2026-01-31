# frozen_string_literal: true

require 'spec_helper'

RSpec.describe JulesRuby::Client do
  describe 'security enforcement' do
    # Ensure we use a fresh configuration for each test to verify init logic
    let(:api_key) { 'test-key' }

    context 'when base_url is HTTP' do
      it 'raises ConfigurationError for insecure remote hosts' do
        expect do
          described_class.new(api_key: api_key, base_url: 'http://example.com')
        end.to raise_error(JulesRuby::ConfigurationError, /Insecure HTTP connection not allowed/)
      end

      it 'allows HTTP for localhost' do
        expect do
          described_class.new(api_key: api_key, base_url: 'http://localhost:3000')
        end.not_to raise_error
      end

      it 'allows HTTP for 127.0.0.1' do
        expect do
          described_class.new(api_key: api_key, base_url: 'http://127.0.0.1:3000')
        end.not_to raise_error
      end

      it 'allows HTTP for [::1]' do
        expect do
          described_class.new(api_key: api_key, base_url: 'http://[::1]:3000')
        end.not_to raise_error
      end

      it 'allows HTTP if explicitly allowed via ENV' do
        allow(ENV).to receive(:[]).with('JULES_ALLOW_INSECURE_HTTP').and_return('true')
        # We also need to stub other ENV calls to avoid nil errors if code checks them
        allow(ENV).to receive(:[]).with('JULES_API_KEY').and_call_original

        expect do
          described_class.new(api_key: api_key, base_url: 'http://example.com')
        end.not_to raise_error
      end
    end

    context 'when base_url is invalid' do
      it 'handles nil host gracefully' do
        # This covers edge cases where URI parsing might return nil host
        # The main URI validation might catch this first, but we want to ensure security check doesn't crash
        expect { described_class.new(api_key: api_key, base_url: 'http:') }
          .to raise_error do |error|
            # We expect either ConfigurationError (our check caught it)
            # or InvalidURIError/ArgumentError (URI parsing caught it)
            is_config_error = error.is_a?(JulesRuby::ConfigurationError)
            is_uri_error = error.is_a?(URI::InvalidURIError) || error.is_a?(ArgumentError)
            expect(is_config_error || is_uri_error).to be true
          end
      end

      it 'wraps URI::InvalidURIError in ConfigurationError' do
        # Force URI.parse to raise InvalidURIError to ensure we cover the rescue block
        allow(URI).to receive(:parse).and_raise(URI::InvalidURIError)

        expect do
          described_class.new(api_key: api_key, base_url: 'bad_uri')
        end.to raise_error(JulesRuby::ConfigurationError, /Invalid base_url/)
      end
    end
  end
end
