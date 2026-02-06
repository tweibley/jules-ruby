# frozen_string_literal: true

require 'spec_helper'

RSpec.describe JulesRuby::Client do
  let(:api_key) { 'test-key' }

  describe 'HTTPS enforcement' do
    it 'raises ConfigurationError for insecure HTTP' do
      expect do
        described_class.new(api_key: api_key, base_url: 'http://example.com')
      end.to raise_error(JulesRuby::ConfigurationError, /Insecure HTTP connection is not allowed/)
    end

    it 'allows HTTPS' do
      expect do
        described_class.new(api_key: api_key, base_url: 'https://example.com')
      end.not_to raise_error
    end

    it 'allows insecure HTTP for localhost' do
      expect do
        described_class.new(api_key: api_key, base_url: 'http://localhost:3000')
      end.not_to raise_error
    end

    it 'allows insecure HTTP for 127.0.0.1' do
      expect do
        described_class.new(api_key: api_key, base_url: 'http://127.0.0.1:3000')
      end.not_to raise_error
    end

    it 'allows insecure HTTP for [::1]' do
      expect do
        described_class.new(api_key: api_key, base_url: 'http://[::1]:3000')
      end.not_to raise_error
    end

    it 'allows insecure HTTP when JULES_ALLOW_INSECURE_HTTP is true' do
      allow(ENV).to receive(:[]).and_call_original
      allow(ENV).to receive(:[]).with('JULES_ALLOW_INSECURE_HTTP').and_return('true')

      expect do
        described_class.new(api_key: api_key, base_url: 'http://example.com')
      end.not_to raise_error
    end

    it 'raises ConfigurationError for invalid URIs' do
      # To ensure we hit the rescue block reliably across ruby versions, we can mock URI.parse
      allow(URI).to receive(:parse).and_raise(URI::InvalidURIError, 'bad uri')

      expect do
        described_class.new(api_key: api_key, base_url: 'bad_url')
      end.to raise_error(JulesRuby::ConfigurationError, /Invalid base_url: bad uri/)
    end
  end
end
