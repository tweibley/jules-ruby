# frozen_string_literal: true

require 'spec_helper'

RSpec.describe JulesRuby::Client do
  describe 'security constraints' do
    let(:api_key) { 'test_key' }

    it 'raises ConfigurationError for insecure HTTP remote hosts' do
      expect do
        described_class.new(api_key: api_key, base_url: 'http://example.com')
      end.to raise_error(JulesRuby::ConfigurationError, /Secure connection \(HTTPS\) required/)
    end

    it 'allows HTTPS remote hosts' do
      expect do
        described_class.new(api_key: api_key, base_url: 'https://example.com')
      end.not_to raise_error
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

    it 'allows HTTP for ::1' do
      expect do
        described_class.new(api_key: api_key, base_url: 'http://[::1]:3000')
      end.not_to raise_error
    end

    it 'raises ConfigurationError for invalid URLs' do
      # URI.parse raises InvalidURIError, we want to wrap it or handle it
      allow(URI).to receive(:parse).and_raise(URI::InvalidURIError)
      expect do
        described_class.new(api_key: api_key, base_url: 'invalid_url')
      end.to raise_error(JulesRuby::ConfigurationError)
    end

    it 'raises ConfigurationError for nil base_url' do
      # Set global config to nil to verify the nil check
      allow(JulesRuby).to receive(:configuration).and_return(JulesRuby::Configuration.new.tap { |c| c.base_url = nil })

      expect do
        described_class.new(api_key: api_key)
      end.to raise_error(JulesRuby::ConfigurationError, 'Base URL cannot be nil.')
    end
  end
end
