# frozen_string_literal: true

require 'spec_helper'

RSpec.describe JulesRuby::Client do
  describe 'Security' do
    context 'when enforcing HTTPS' do
      it 'raises ConfigurationError for insecure http URL' do
        expect do
          described_class.new(api_key: 'test', base_url: 'http://example.com')
        end.to raise_error(JulesRuby::ConfigurationError, /base_url must be HTTPS/)
      end

      it 'allows https URL' do
        expect do
          described_class.new(api_key: 'test', base_url: 'https://example.com')
        end.not_to raise_error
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
    end
  end
end
