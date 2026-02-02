# frozen_string_literal: true

require 'spec_helper'

RSpec.describe JulesRuby::Client do
  let(:api_key) { 'test-api-key' }

  describe 'HTTPS Enforcement' do
    it 'allows HTTPS base_url' do
      expect do
        described_class.new(api_key: api_key, base_url: 'https://example.com')
      end.not_to raise_error
    end

    it 'raises ConfigurationError for insecure HTTP to remote host' do
      expect do
        described_class.new(api_key: api_key, base_url: 'http://example.com')
      end.to raise_error(JulesRuby::ConfigurationError, /Insecure HTTP connections are not allowed/)
    end

    it 'allows HTTP to localhost' do
      expect do
        described_class.new(api_key: api_key, base_url: 'http://localhost:3000')
      end.not_to raise_error
    end

    it 'allows HTTP to 127.0.0.1' do
      expect do
        described_class.new(api_key: api_key, base_url: 'http://127.0.0.1:3000')
      end.not_to raise_error
    end

    it 'allows HTTP to [::1]' do
      expect do
        described_class.new(api_key: api_key, base_url: 'http://[::1]:3000')
      end.not_to raise_error
    end

    it 'allows insecure HTTP when env var is set' do
      allow(ENV).to receive(:[]).and_call_original
      allow(ENV).to receive(:[]).with('JULES_ALLOW_INSECURE_HTTP').and_return('true')

      expect do
        described_class.new(api_key: api_key, base_url: 'http://example.com')
      end.not_to raise_error
    end

    it 'raises ConfigurationError for invalid URIs' do
      # Mock URI.parse to raise InvalidURIError because modern URI libraries are very permissive
      allow(URI).to receive(:parse).and_raise(URI::InvalidURIError)

      expect do
        described_class.new(api_key: api_key, base_url: 'invalid_uri')
      end.to raise_error(JulesRuby::ConfigurationError, /Invalid base_url/)
    end
  end
end
