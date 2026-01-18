# frozen_string_literal: true

require 'spec_helper'

RSpec.describe JulesRuby::Client do
  describe 'security' do
    it 'raises ConfigurationError when base_url is insecure' do
      expect do
        described_class.new(api_key: 'test', base_url: 'http://example.com')
      end.to raise_error(JulesRuby::ConfigurationError, /HTTPS is required/)
    end

    it 'allows http for localhost' do
      expect do
        described_class.new(api_key: 'test', base_url: 'http://localhost:3000')
      end.not_to raise_error
    end

    it 'allows http for 127.0.0.1' do
      expect do
        described_class.new(api_key: 'test', base_url: 'http://127.0.0.1:3000')
      end.not_to raise_error
    end

    it 'allows http for [::1]' do
      expect do
        described_class.new(api_key: 'test', base_url: 'http://[::1]:3000')
      end.not_to raise_error
    end

    it 'allows https for any host' do
      expect do
        described_class.new(api_key: 'test', base_url: 'https://example.com')
      end.not_to raise_error
    end

    it 'handles invalid URIs gracefully' do
      # Depending on implementation, this might raise ConfigurationError or let URI error bubble up.
      # Ideally we wrap it.
      expect do
        described_class.new(api_key: 'test', base_url: 'invalid-uri')
      end.to raise_error(JulesRuby::ConfigurationError)
    end

    it 'handles URI::InvalidURIError' do
      allow(URI).to receive(:parse).and_raise(URI::InvalidURIError)
      expect do
        described_class.new(api_key: 'test', base_url: 'bad')
      end.to raise_error(JulesRuby::ConfigurationError, /Invalid base_url/)
    end
  end
end
