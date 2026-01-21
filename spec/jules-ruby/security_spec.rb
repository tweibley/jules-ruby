# frozen_string_literal: true

require 'spec_helper'

RSpec.describe JulesRuby::Client do
  describe 'Security' do
    context 'when enforcing HTTPS' do
      # Using a valid API key to ensure we don't fail on missing key
      let(:api_key) { 'valid_key' }

      it 'raises ConfigurationError for http:// schemes on remote hosts' do
        expect {
          described_class.new(api_key: api_key, base_url: 'http://api.example.com')
        }.to raise_error(JulesRuby::ConfigurationError, /HTTPS is required for remote hosts/)
      end

      it 'allows http:// scheme for localhost' do
        expect {
          described_class.new(api_key: api_key, base_url: 'http://localhost:3000')
        }.not_to raise_error
      end

      it 'allows http:// scheme for 127.0.0.1' do
        expect {
          described_class.new(api_key: api_key, base_url: 'http://127.0.0.1:3000')
        }.not_to raise_error
      end

      it 'allows http:// scheme for [::1]' do
        expect {
          described_class.new(api_key: api_key, base_url: 'http://[::1]:3000')
        }.not_to raise_error
      end

      it 'allows https:// schemes' do
        expect {
          described_class.new(api_key: api_key, base_url: 'https://api.example.com')
        }.not_to raise_error
      end

      it 'raises ConfigurationError for invalid URLs' do
        # URI.parse is lenient, so we need something truly awful or mock it
        allow(URI).to receive(:parse).and_raise(URI::InvalidURIError)
        expect {
          described_class.new(api_key: api_key, base_url: 'invalid_url')
        }.to raise_error(JulesRuby::ConfigurationError, /Invalid base_url/)
      end
    end
  end
end
