# frozen_string_literal: true

require 'spec_helper'

RSpec.describe JulesRuby::Client do
  let(:api_key) { 'test_api_key' }

  describe 'security' do
    context 'when base_url is insecure (HTTP)' do
      it 'raises ConfigurationError for public domains' do
        expect do
          described_class.new(api_key: api_key, base_url: 'http://example.com')
        end.to raise_error(JulesRuby::ConfigurationError, /HTTPS is required/)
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
    end

    context 'when base_url is secure (HTTPS)' do
      it 'does not raise error' do
        expect do
          described_class.new(api_key: api_key, base_url: 'https://example.com')
        end.not_to raise_error
      end
    end

    context 'when base_url is invalid' do
      it 'raises ConfigurationError' do
        expect do
          described_class.new(api_key: api_key, base_url: '::not_a_url::')
        end.to raise_error(JulesRuby::ConfigurationError, /Invalid base URL/)
      end
    end
  end
end
