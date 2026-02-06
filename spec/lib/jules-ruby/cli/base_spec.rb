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
      # Mock shell.set_color to return the string itself to simplify testing
      allow(command.shell).to receive(:set_color) { |str, *_args| str }
      allow(command).to receive(:warn)
    end

    it 'outputs JSON error if format is json' do
      allow(command).to receive(:options).and_return({ format: 'json' })
      allow($stdout).to receive(:puts)
      expect { command.call_error(StandardError.new('fail')) }.to raise_error(SystemExit)
      expect($stdout).to have_received(:puts).with(include('"error":"fail"'))
    end

    it 'warns with generic error for unknown exceptions' do
      expect { command.call_error(StandardError.new('fail')) }.to raise_error(SystemExit)
      expect(command).to have_received(:warn).with('Error: fail')
      expect(command).to have_received(:warn).with('')
    end

    it 'warns with specific hint for AuthenticationError' do
      err = JulesRuby::AuthenticationError.new('Bad credentials')
      expect { command.call_error(err) }.to raise_error(SystemExit)
      expect(command).to have_received(:warn).with('Authentication Failed: Bad credentials')
      expect(command).to have_received(:warn).with('Tip: Check your JULES_API_KEY environment variable or .env file.')
    end

    it 'warns with specific hint for NotFoundError' do
      err = JulesRuby::NotFoundError.new('Missing session')
      expect { command.call_error(err) }.to raise_error(SystemExit)
      expect(command).to have_received(:warn).with('Not Found: Missing session')
      expect(command).to have_received(:warn)
        .with("Tip: Check that the ID is correct. Use 'jules-ruby sessions list' to see available items.")
    end

    it 'warns with specific hint for RateLimitError' do
      err = JulesRuby::RateLimitError.new('Too fast')
      expect { command.call_error(err) }.to raise_error(SystemExit)
      expect(command).to have_received(:warn).with('Rate Limit Exceeded: Too fast')
      expect(command).to have_received(:warn).with('Tip: Please wait a moment before trying again.')
    end

    it 'warns with specific hint for ConfigurationError' do
      err = JulesRuby::ConfigurationError.new('Bad config')
      expect { command.call_error(err) }.to raise_error(SystemExit)
      expect(command).to have_received(:warn).with('Configuration Error: Bad config')
      expect(command).to have_received(:warn).with("Tip: Run 'jules-ruby help' for configuration instructions.")
    end
  end
end
