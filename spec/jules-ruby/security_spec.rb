# frozen_string_literal: true

require 'spec_helper'

RSpec.describe JulesRuby::Client do
  describe 'security' do
    describe 'HTTPS enforcement' do
      it 'raises ConfigurationError for insecure HTTP base_url on non-local host' do
        expect do
          described_class.new(api_key: 'test', base_url: 'http://example.com')
        end.to raise_error(JulesRuby::ConfigurationError, /Insecure base_url/)
      end

      it 'allows HTTPS base_url' do
        expect do
          described_class.new(api_key: 'test', base_url: 'https://example.com')
        end.not_to raise_error
      end

      it 'allows HTTP base_url for localhost' do
        expect do
          described_class.new(api_key: 'test', base_url: 'http://localhost:3000')
        end.not_to raise_error
      end

      it 'allows HTTP base_url for 127.0.0.1' do
        expect do
          described_class.new(api_key: 'test', base_url: 'http://127.0.0.1:3000')
        end.not_to raise_error
      end

      it 'allows HTTP base_url for ::1' do
        expect do
          described_class.new(api_key: 'test', base_url: 'http://[::1]:3000')
        end.not_to raise_error
      end

      it 'raises ConfigurationError for invalid base_url' do
        # URI.parse might not raise for some strings, but let's try something broken
        # If URI.parse raises InvalidURIError, we want ConfigurationError.
        allow(URI).to receive(:parse).and_raise(URI::InvalidURIError)

        expect do
          described_class.new(api_key: 'test', base_url: 'bad_url')
        end.to raise_error(JulesRuby::ConfigurationError, /Invalid base_url/)
      end

      it 'handles nil host gracefully' do
        # http:path has nil host
        expect do
          described_class.new(api_key: 'test', base_url: 'http:path')
        end.to raise_error(JulesRuby::ConfigurationError, /Insecure base_url/)
      end

      context 'with allow_insecure_http configuration' do
        after { JulesRuby.reset_configuration! }

        it 'allows insecure HTTP when allowed explicitly' do
          JulesRuby.configure { |c| c.allow_insecure_http = true }

          expect do
            described_class.new(api_key: 'test', base_url: 'http://example.com')
          end.not_to raise_error
        end

        it 'allows insecure HTTP via environment variable' do
          allow(ENV).to receive(:fetch).with('JULES_API_KEY', nil).and_return('test')
          allow(ENV).to receive(:fetch).with('JULES_ALLOW_INSECURE_HTTP', 'false').and_return('true')

          # Reset to pick up mocked ENV
          JulesRuby.reset_configuration!

          expect do
            described_class.new(api_key: 'test', base_url: 'http://example.com')
          end.not_to raise_error
        end
      end
    end
  end
end
