# frozen_string_literal: true

require 'spec_helper'

RSpec.describe JulesRuby::Client do
  let(:api_key) { 'test_api_key' }

  describe '#initialize security checks' do
    it 'allows HTTPS URLs' do
      expect do
        described_class.new(api_key: api_key, base_url: 'https://example.com')
      end.not_to raise_error
    end

    it 'allows localhost HTTP URLs' do
      expect do
        described_class.new(api_key: api_key, base_url: 'http://localhost:3000')
      end.not_to raise_error
    end

    it 'allows 127.0.0.1 HTTP URLs' do
      expect do
        described_class.new(api_key: api_key, base_url: 'http://127.0.0.1:8080')
      end.not_to raise_error
    end

    it 'allows [::1] HTTP URLs' do
      expect do
        described_class.new(api_key: api_key, base_url: 'http://[::1]:8080')
      end.not_to raise_error
    end

    it 'raises ConfigurationError for insecure HTTP URLs' do
      expect do
        described_class.new(api_key: api_key, base_url: 'http://example.com')
      end.to raise_error(JulesRuby::ConfigurationError, /Insecure base_url/)
    end

    it 'raises ConfigurationError for non-HTTP/HTTPS schemes' do
      expect do
        described_class.new(api_key: api_key, base_url: 'ftp://example.com')
      end.to raise_error(JulesRuby::ConfigurationError, /Insecure base_url/)
    end

    it 'raises ConfigurationError for invalid base_url' do
      # URI.parse raises InvalidURIError for some inputs, but it's permissive.
      # We mock it to ensure the rescue block is hit.
      allow(URI).to receive(:parse).and_raise(URI::InvalidURIError)
      expect do
        described_class.new(api_key: api_key, base_url: 'invalid_url')
      end.to raise_error(JulesRuby::ConfigurationError, /Invalid base_url format/)
    end

    context 'with JULES_ALLOW_INSECURE_HTTP=true' do
      before do
        allow(ENV).to receive(:[]).and_call_original
        allow(ENV).to receive(:[]).with('JULES_ALLOW_INSECURE_HTTP').and_return('true')
      end

      it 'allows insecure HTTP URLs' do
        expect do
          described_class.new(api_key: api_key, base_url: 'http://example.com')
        end.not_to raise_error
      end
    end
  end
end
