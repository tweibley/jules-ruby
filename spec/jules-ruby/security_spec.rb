# frozen_string_literal: true

require 'spec_helper'

RSpec.describe JulesRuby::Client do
  describe 'security' do
    let(:api_key) { 'dummy_key' }

    context 'when enforcing HTTPS' do
      it 'raises ConfigurationError for insecure HTTP URL' do
        expect do
          described_class.new(api_key: api_key, base_url: 'http://api.example.com')
        end.to raise_error(JulesRuby::ConfigurationError, /Insecure HTTP connection is not allowed/)
      end

      it 'allows HTTPS URL' do
        expect do
          described_class.new(api_key: api_key, base_url: 'https://api.example.com')
        end.not_to raise_error
      end
    end

    context 'when allowing insecure connections' do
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

      it 'allows HTTP when JULES_ALLOW_INSECURE_HTTP is true' do
        allow(ENV).to receive(:[]).and_call_original
        allow(ENV).to receive(:[]).with('JULES_ALLOW_INSECURE_HTTP').and_return('true')

        expect do
          described_class.new(api_key: api_key, base_url: 'http://api.example.com')
        end.not_to raise_error
      end

      it 'raises error when JULES_ALLOW_INSECURE_HTTP is false' do
        allow(ENV).to receive(:[]).and_call_original
        allow(ENV).to receive(:[]).with('JULES_ALLOW_INSECURE_HTTP').and_return('false')

        expect do
          described_class.new(api_key: api_key, base_url: 'http://api.example.com')
        end.to raise_error(JulesRuby::ConfigurationError)
      end
    end
  end
end
