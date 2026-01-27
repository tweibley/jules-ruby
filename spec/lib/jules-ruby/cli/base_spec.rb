# frozen_string_literal: true

require 'spec_helper'
require 'jules-ruby/cli/base'
require 'jules-ruby/errors'

# Test helper class defined outside RSpec block to avoid Lint/ConstantDefinitionInBlock
class TestBaseCommand < JulesRuby::Commands::Base
  no_commands do
    def call_truncate(str, len)
      truncate(str, len)
    end

    def call_error(err)
      error_exit(err)
    end
  end
end

RSpec.describe JulesRuby::Commands::Base do
  let(:command) { TestBaseCommand.new }

  describe '#truncate' do
    it 'returns empty string for nil' do
      expect(command.call_truncate(nil, 10)).to eq('')
    end

    it 'returns string if shorter than length' do
      expect(command.call_truncate('hello', 10)).to eq('hello')
    end

    it 'truncates string if longer than length' do
      expect(command.call_truncate('hello world', 8)).to eq('hello...')
    end
  end

  describe '#error_exit' do
    before do
      # Mock shell.set_color to return the message as is for easier verification
      allow(command.shell).to receive(:set_color) { |msg, _color| msg }
      allow(command).to receive(:warn)
      allow(command).to receive(:puts)
    end

    context 'with AuthenticationError' do
      it 'warns with specific tip' do
        error = JulesRuby::AuthenticationError.new('Invalid key')
        expect { command.call_error(error) }.to raise_error(SystemExit)
        expect(command).to have_received(:warn).with('Error: Invalid key')
        expect(command).to have_received(:warn).with('Tip: Check your JULES_API_KEY environment variable or .env file.')
      end
    end

    context 'with NotFoundError' do
      it 'warns with specific tip' do
        error = JulesRuby::NotFoundError.new('Not found')
        expect { command.call_error(error) }.to raise_error(SystemExit)
        expect(command).to have_received(:warn).with('Error: Not found')
        expect(command).to have_received(:warn).with('Tip: Check if the resource exists and you have access to it.')
      end
    end

    context 'with RateLimitError' do
      it 'warns with specific tip' do
        error = JulesRuby::RateLimitError.new('Rate limited')
        expect { command.call_error(error) }.to raise_error(SystemExit)
        expect(command).to have_received(:warn).with('Error: Rate limited')
        expect(command).to have_received(:warn).with('Tip: You are being rate limited. Please try again later.')
      end
    end

    context 'with ConfigurationError' do
      it 'warns with specific tip' do
        error = JulesRuby::ConfigurationError.new('Bad config')
        expect { command.call_error(error) }.to raise_error(SystemExit)
        expect(command).to have_received(:warn).with('Error: Bad config')
        expect(command).to have_received(:warn).with('Tip: Please check your configuration.')
      end
    end

    context 'with generic error' do
      it 'warns with generic message only' do
        error = StandardError.new('fail')
        expect { command.call_error(error) }.to raise_error(SystemExit)
        expect(command).to have_received(:warn).with('Error: fail')
        expect(command).not_to have_received(:warn).with(/^Tip:/)
      end
    end

    context 'with JSON format' do
      it 'outputs JSON error regardless of error type' do
        allow(command).to receive(:options).and_return({ format: 'json' })

        error = JulesRuby::AuthenticationError.new('Invalid key')
        expect { command.call_error(error) }.to raise_error(SystemExit)

        expect(command).to have_received(:puts).with(include('"error":"Invalid key"'))
        expect(command).not_to have_received(:warn)
      end
    end
  end
end
