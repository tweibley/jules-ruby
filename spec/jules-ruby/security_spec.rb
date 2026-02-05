# frozen_string_literal: true

require 'spec_helper'

RSpec.describe JulesRuby::Client do
  let(:api_key) { 'test_api_key' }

  describe 'HTTPS Enforcement' do
    it 'allows HTTPS URLs' do
      expect do
        described_class.new(api_key: api_key, base_url: 'https://api.example.com')
      end.not_to raise_error
    end

    it 'raises ConfigurationError for HTTP URLs on non-local hosts' do
      expect do
        described_class.new(api_key: api_key, base_url: 'http://api.example.com')
      end.to raise_error(JulesRuby::ConfigurationError, /Insecure base_url/)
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

    it 'allows HTTP when JULES_ALLOW_INSECURE_HTTP is true' do
      allow(ENV).to receive(:[]).and_call_original
      allow(ENV).to receive(:[]).with('JULES_ALLOW_INSECURE_HTTP').and_return('true')

      expect do
        described_class.new(api_key: api_key, base_url: 'http://api.example.com')
      end.not_to raise_error
    end

    it 'validates base_url format and raises ConfigurationError for invalid URIs' do
      # Mock URI.parse to raise InvalidURIError since standard URI.parse is very permissive
      allow(URI).to receive(:parse).with('http:invalid_url').and_raise(URI::InvalidURIError)

      expect do
        described_class.new(api_key: api_key, base_url: 'http:invalid_url')
      end.to raise_error(JulesRuby::ConfigurationError, /Invalid base_url/)
    end

    it 'raises ConfigurationError for malformed URI that URI.parse might accept but has nil host' do
      # e.g. "http:" might parse but have nil host depending on implementation
      # We just want to ensure our logic handles nil host if it occurs

      # Force a scenario where host is nil but scheme is http
      bad_uri = URI::Generic.new('http', nil, nil, nil, nil, nil, nil, nil, nil)
      allow(URI).to receive(:parse).with('http:').and_return(bad_uri)

      expect do
        described_class.new(api_key: api_key, base_url: 'http:')
      end.to raise_error(JulesRuby::ConfigurationError, /Insecure base_url/)
    end
  end
end
