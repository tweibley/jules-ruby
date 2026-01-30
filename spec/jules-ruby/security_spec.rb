# frozen_string_literal: true

require 'spec_helper'

RSpec.describe JulesRuby::Client do
  let(:api_key) { 'test-api-key' }

  describe 'HTTPS enforcement' do
    it 'raises ConfigurationError for insecure HTTP to remote host' do
      expect do
        described_class.new(api_key: api_key, base_url: 'http://example.com')
      end.to raise_error(JulesRuby::ConfigurationError, /Insecure HTTP/)
    end

    it 'allows HTTPS to remote host' do
      expect do
        described_class.new(api_key: api_key, base_url: 'https://example.com')
      end.not_to raise_error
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

    it 'allows HTTP when JULES_ALLOW_INSECURE_HTTP is set' do
      # We need to stub ENV fetch as well if the code uses it, or [] if it uses that.
      # The implementation will likely use ENV['JULES_ALLOW_INSECURE_HTTP']
      allow(ENV).to receive(:[]).and_call_original
      allow(ENV).to receive(:[]).with('JULES_ALLOW_INSECURE_HTTP').and_return('true')

      expect do
        described_class.new(api_key: api_key, base_url: 'http://example.com')
      end.not_to raise_error
    end

    it 'raises ConfigurationError for invalid URI' do
      allow(URI).to receive(:parse).and_raise(URI::InvalidURIError)
      expect do
        described_class.new(api_key: api_key, base_url: 'invalid_url')
      end.to raise_error(JulesRuby::ConfigurationError, /Invalid base_url/)
    end
  end
end
