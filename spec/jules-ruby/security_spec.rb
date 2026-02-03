# frozen_string_literal: true

require 'spec_helper'

RSpec.describe JulesRuby::Client do
  describe 'security' do
    describe '#initialize' do
      it 'raises ConfigurationError for insecure HTTP base_url' do
        expect do
          described_class.new(api_key: 'test', base_url: 'http://example.com')
        end.to raise_error(JulesRuby::ConfigurationError, /HTTPS is required for security/)
      end

      it 'allows HTTPS base_url' do
        expect do
          described_class.new(api_key: 'test', base_url: 'https://example.com')
        end.not_to raise_error
      end

      it 'allows insecure HTTP for localhost' do
        expect do
          described_class.new(api_key: 'test', base_url: 'http://localhost:8080')
        end.not_to raise_error
      end

      it 'allows insecure HTTP for 127.0.0.1' do
        expect do
          described_class.new(api_key: 'test', base_url: 'http://127.0.0.1:8080')
        end.not_to raise_error
      end

      it 'allows insecure HTTP for IPv6 loopback [::1]' do
        expect do
          described_class.new(api_key: 'test', base_url: 'http://[::1]:8080')
        end.not_to raise_error
      end

      it 'allows insecure HTTP when JULES_ALLOW_INSECURE_HTTP is true' do
        allow(ENV).to receive(:[]).and_call_original
        allow(ENV).to receive(:[]).with('JULES_ALLOW_INSECURE_HTTP').and_return('true')

        expect do
          described_class.new(api_key: 'test', base_url: 'http://example.com')
        end.not_to raise_error
      end

      it 'raises ConfigurationError when URI parsing fails' do
        allow(URI).to receive(:parse).and_raise(URI::InvalidURIError)
        expect do
          described_class.new(api_key: 'test', base_url: 'bad_url')
        end.to raise_error(JulesRuby::ConfigurationError, /Invalid base_url/)
      end
    end
  end
end
