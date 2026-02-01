# frozen_string_literal: true

require 'spec_helper'

RSpec.describe JulesRuby::Client do
  let(:api_key) { 'test_api_key' }

  describe 'Security Enforcements' do
    context 'when base_url is insecure (http)' do
      let(:insecure_url) { 'http://example.com' }

      it 'raises ConfigurationError' do
        expect do
          described_class.new(api_key: api_key, base_url: insecure_url)
        end.to raise_error(JulesRuby::ConfigurationError, /HTTPS required/)
      end

      context 'when host is localhost' do
        let(:localhost_url) { 'http://localhost:3000' }

        it 'allows http' do
          expect do
            described_class.new(api_key: api_key, base_url: localhost_url)
          end.not_to raise_error
        end
      end

      context 'when host is 127.0.0.1' do
        let(:ip_url) { 'http://127.0.0.1:3000' }

        it 'allows http' do
          expect do
            described_class.new(api_key: api_key, base_url: ip_url)
          end.not_to raise_error
        end
      end

      context 'when host is [::1]' do
        let(:ipv6_url) { 'http://[::1]:3000' }

        it 'allows http' do
          expect do
            described_class.new(api_key: api_key, base_url: ipv6_url)
          end.not_to raise_error
        end
      end

      context 'when JULES_ALLOW_INSECURE_HTTP is set' do
        before do
          allow(ENV).to receive(:[]).and_call_original
          allow(ENV).to receive(:[]).with('JULES_ALLOW_INSECURE_HTTP').and_return('true')
        end

        it 'allows http' do
          expect do
            described_class.new(api_key: api_key, base_url: insecure_url)
          end.not_to raise_error
        end
      end
    end

    context 'when base_url is secure (https)' do
      let(:secure_url) { 'https://example.com' }

      it 'does not raise error' do
        expect do
          described_class.new(api_key: api_key, base_url: secure_url)
        end.not_to raise_error
      end
    end

    context 'when base_url is invalid' do
      let(:invalid_url) { 'http: ' }

      it 'raises ConfigurationError' do
        allow(URI).to receive(:parse).and_raise(URI::InvalidURIError)
        expect do
          described_class.new(api_key: api_key, base_url: invalid_url)
        end.to raise_error(JulesRuby::ConfigurationError, /Invalid base_url/)
      end
    end
  end
end
