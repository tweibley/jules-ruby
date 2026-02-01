# frozen_string_literal: true

require 'spec_helper'
require 'jules-ruby/cli/base'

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
      # Mock shell.set_color to return the text as-is for easy verification
      allow(command.shell).to receive(:set_color) { |text, *_args| text }
      allow(command).to receive(:warn)
    end

    it 'warns and exits with generic error' do
      expect { command.call_error(StandardError.new('fail')) }.to raise_error(SystemExit)
      expect(command).to have_received(:warn).with('Error: fail')
    end

    it 'provides hint for AuthenticationError' do
      expect { command.call_error(JulesRuby::AuthenticationError.new('auth fail')) }.to raise_error(SystemExit)
      expect(command).to have_received(:warn).with('Error: auth fail')
      expect(command).to have_received(:warn).with('Tip: Please check your API key in .env or JULES_API_KEY environment variable.')
    end

    it 'provides hint for ConfigurationError' do
      expect { command.call_error(JulesRuby::ConfigurationError.new('config fail')) }.to raise_error(SystemExit)
      expect(command).to have_received(:warn).with('Error: config fail')
      expect(command).to have_received(:warn).with('Tip: Please check your configuration settings.')
    end

    it 'provides hint for NotFoundError' do
      expect { command.call_error(JulesRuby::NotFoundError.new('not found')) }.to raise_error(SystemExit)
      expect(command).to have_received(:warn).with('Error: not found')
      expect(command).to have_received(:warn).with('Tip: Please check the ID or name and try again.')
    end

    it 'provides hint for RateLimitError' do
      expect { command.call_error(JulesRuby::RateLimitError.new('rate limit')) }.to raise_error(SystemExit)
      expect(command).to have_received(:warn).with('Error: rate limit')
      expect(command).to have_received(:warn).with('Tip: Rate limit exceeded. Please wait a moment before trying again.')
    end

    it 'outputs JSON error if format is json' do
      allow(command).to receive(:options).and_return({ format: 'json' })
      allow($stdout).to receive(:puts)
      expect { command.call_error(StandardError.new('fail')) }.to raise_error(SystemExit)
      expect($stdout).to have_received(:puts).with(include('"error":"fail"'))
      # Should not print tips in JSON mode
      expect(command).not_to have_received(:warn)
    end
  end
end
