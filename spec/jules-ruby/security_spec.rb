# frozen_string_literal: true

require 'spec_helper'

RSpec.describe JulesRuby::Client do
  describe 'Security enforcement' do
    context 'when using HTTPS' do
      it 'allows secure remote URLs' do
        expect do
          described_class.new(api_key: 'test', base_url: 'https://api.example.com')
        end.not_to raise_error
      end
    end

    context 'when using HTTP' do
      it 'raises ConfigurationError for remote hosts' do
        expect do
          described_class.new(api_key: 'test', base_url: 'http://api.example.com')
        end.to raise_error(JulesRuby::ConfigurationError, /Insecure connection/)
      end

      it 'allows localhost' do
        expect do
          described_class.new(api_key: 'test', base_url: 'http://localhost:3000')
        end.not_to raise_error
      end

      it 'allows 127.0.0.1' do
        expect do
          described_class.new(api_key: 'test', base_url: 'http://127.0.0.1:3000')
        end.not_to raise_error
      end

      it 'allows IPv6 loopback [::1]' do
        expect do
          described_class.new(api_key: 'test', base_url: 'http://[::1]:3000')
        end.not_to raise_error
      end
    end

    context 'when URL is invalid' do
      it 'raises ConfigurationError' do
        expect do
          described_class.new(api_key: 'test', base_url: 'http:path')
        end.to raise_error(JulesRuby::ConfigurationError)
      end

      it 'rescues InvalidURIError and raises ConfigurationError' do
        allow(URI).to receive(:parse).and_raise(URI::InvalidURIError)
        expect do
          described_class.new(api_key: 'test', base_url: 'bad_url')
        end.to raise_error(JulesRuby::ConfigurationError, /Invalid base_url/)
      end
    end
  end
end
