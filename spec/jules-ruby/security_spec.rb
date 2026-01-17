# frozen_string_literal: true

require 'spec_helper'

RSpec.describe JulesRuby::Client do
  describe 'Security enforcement' do
    let(:api_key) { 'test_key' }

    it 'allows HTTPS base_url' do
      expect {
        described_class.new(api_key: api_key, base_url: 'https://api.example.com')
      }.not_to raise_error
    end

    it 'allows HTTP base_url for localhost' do
      expect {
        described_class.new(api_key: api_key, base_url: 'http://localhost:3000')
      }.not_to raise_error
    end

    it 'allows HTTP base_url for IPv4 loopback' do
      expect {
        described_class.new(api_key: api_key, base_url: 'http://127.0.0.1:3000')
      }.not_to raise_error
    end

    it 'allows HTTP base_url for IPv6 loopback' do
      expect {
        described_class.new(api_key: api_key, base_url: 'http://[::1]:3000')
      }.not_to raise_error
    end

    it 'raises ConfigurationError for insecure HTTP base_url' do
      expect {
        described_class.new(api_key: api_key, base_url: 'http://api.example.com')
      }.to raise_error(JulesRuby::ConfigurationError, /Secure connection required/)
    end

    it 'raises ConfigurationError for invalid scheme' do
      expect {
        described_class.new(api_key: api_key, base_url: 'ftp://api.example.com')
      }.to raise_error(JulesRuby::ConfigurationError, /Secure connection required/)
    end
  end
end
