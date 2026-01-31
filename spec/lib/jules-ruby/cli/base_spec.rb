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

    def call_hint(err)
      error_hint(err)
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
      allow(command).to receive(:warn)
      # Mock shell.set_color to return the input string for easier verification
      allow(command.shell).to receive(:set_color) { |str, *| str }
    end

    it 'warns and exits' do
      expect { command.call_error(StandardError.new('fail')) }.to raise_error(SystemExit)
      expect(command).to have_received(:warn).with('Error: fail')
    end

    it 'outputs JSON error if format is json' do
      allow(command).to receive(:options).and_return({ format: 'json' })
      allow($stdout).to receive(:puts)
      expect { command.call_error(StandardError.new('fail')) }.to raise_error(SystemExit)
      expect($stdout).to have_received(:puts).with(include('"error":"fail"'))
    end

    context 'with known errors' do
      it 'provides a hint for AuthenticationError' do
        error = JulesRuby::AuthenticationError.new('invalid key')
        expect { command.call_error(error) }.to raise_error(SystemExit)
        expect(command).to have_received(:warn).with('Error: invalid key')
        expect(command).to have_received(:warn).with('Hint: Check your API key. You can find it at https://developers.google.com/jules/api')
      end

      it 'provides a hint for ConfigurationError' do
        error = JulesRuby::ConfigurationError.new('missing config')
        expect { command.call_error(error) }.to raise_error(SystemExit)
        expect(command).to have_received(:warn).with('Error: missing config')
        expect(command).to have_received(:warn).with('Hint: Ensure JULES_API_KEY is set in your environment or .env file')
      end

      it 'provides a hint for NotFoundError' do
        error = JulesRuby::NotFoundError.new('not found')
        expect { command.call_error(error) }.to raise_error(SystemExit)
        expect(command).to have_received(:warn).with('Error: not found')
        expect(command).to have_received(:warn).with('Hint: Check the ID or URL you provided')
      end

      it 'provides a hint for RateLimitError' do
        error = JulesRuby::RateLimitError.new('too fast')
        expect { command.call_error(error) }.to raise_error(SystemExit)
        expect(command).to have_received(:warn).with('Error: too fast')
        expect(command).to have_received(:warn).with('Hint: Please wait a moment before trying again')
      end

      it 'does not output hints in JSON mode' do
        allow(command).to receive(:options).and_return({ format: 'json' })
        allow($stdout).to receive(:puts)

        error = JulesRuby::AuthenticationError.new('invalid key')
        expect { command.call_error(error) }.to raise_error(SystemExit)

        expect($stdout).to have_received(:puts).with(include('"error":"invalid key"'))
        expect(command).not_to have_received(:warn)
      end
    end
  end

  describe '#error_hint' do
    it 'returns nil for generic errors' do
      expect(command.call_hint(StandardError.new)).to be_nil
    end

    it 'returns correct hint for AuthenticationError' do
      hint = command.call_hint(JulesRuby::AuthenticationError.new)
      expect(hint).to include('Check your API key')
    end
  end
end
