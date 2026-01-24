# frozen_string_literal: true

require 'spec_helper'

RSpec.describe JulesRuby::Client do
  describe 'Security enforcement' do
    it 'raises ConfigurationError if base_url is not HTTPS' do
      expect do
        described_class.new(api_key: 'test', base_url: 'http://example.com')
      end.to raise_error(JulesRuby::ConfigurationError, /HTTPS is required/)
    end

    it 'allows HTTP for localhost' do
      expect do
        described_class.new(api_key: 'test', base_url: 'http://localhost:3000')
      end.not_to raise_error
    end

    it 'allows HTTP for 127.0.0.1' do
      expect do
        described_class.new(api_key: 'test', base_url: 'http://127.0.0.1:3000')
      end.not_to raise_error
    end

    it 'allows HTTP for ::1' do
      expect do
        described_class.new(api_key: 'test', base_url: 'http://[::1]:3000')
      end.not_to raise_error
    end

    it 'allows HTTPS for remote hosts' do
      expect do
        described_class.new(api_key: 'test', base_url: 'https://api.example.com')
      end.not_to raise_error
    end

    it 'validates URL format' do
      expect do
        described_class.new(api_key: 'test', base_url: 'not-a-url')
      end.to raise_error(JulesRuby::ConfigurationError, /HTTPS is required/)
    end

    it 'handles URI parsing errors' do
      allow(URI).to receive(:parse).and_raise(URI::InvalidURIError)
      expect do
        described_class.new(api_key: 'test', base_url: 'bad_url')
      end.to raise_error(JulesRuby::ConfigurationError, /Invalid base_url/)
    end
  end
end
