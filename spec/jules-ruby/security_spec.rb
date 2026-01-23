# frozen_string_literal: true

require 'spec_helper'

RSpec.describe JulesRuby::Client do
  describe 'security enforcement' do
    let(:valid_api_key) { 'test-api-key' }

    it 'raises ConfigurationError for insecure remote hosts' do
      expect {
        described_class.new(base_url: 'http://example.com', api_key: valid_api_key)
      }.to raise_error(JulesRuby::ConfigurationError, /HTTPS required/)
    end

    it 'allows HTTPS for remote hosts' do
      expect {
        described_class.new(base_url: 'https://example.com', api_key: valid_api_key)
      }.not_to raise_error
    end

    it 'allows HTTP for localhost' do
      expect {
        described_class.new(base_url: 'http://localhost', api_key: valid_api_key)
      }.not_to raise_error
    end

    it 'allows HTTP for 127.0.0.1' do
      expect {
        described_class.new(base_url: 'http://127.0.0.1', api_key: valid_api_key)
      }.not_to raise_error
    end

    it 'allows HTTP for IPv6 loopback' do
      expect {
        described_class.new(base_url: 'http://[::1]', api_key: valid_api_key)
      }.not_to raise_error
    end

    it 'raises ConfigurationError for invalid URLs' do
      expect {
        described_class.new(base_url: 'not-a-url', api_key: valid_api_key)
      }.to raise_error(JulesRuby::ConfigurationError)
    end

    it 'rescues URI::InvalidURIError and raises ConfigurationError' do
      allow(URI).to receive(:parse).and_raise(URI::InvalidURIError)
      expect {
        described_class.new(base_url: 'http://example.com', api_key: valid_api_key)
      }.to raise_error(JulesRuby::ConfigurationError, /Invalid base_url/)
    end
  end
end
