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
      # Mock shell.set_color to return the string itself so we can match content
      allow(command.shell).to receive(:set_color) { |msg, _| msg }
    end

    it 'warns and exits' do
      allow(command).to receive(:warn)
      expect { command.call_error(StandardError.new('fail')) }.to raise_error(SystemExit)
      expect(command).to have_received(:warn).with('Error: fail')
    end

    it 'outputs JSON error if format is json' do
      allow(command).to receive(:options).and_return({ format: 'json' })
      allow($stdout).to receive(:puts)
      expect { command.call_error(StandardError.new('fail')) }.to raise_error(SystemExit)
      expect($stdout).to have_received(:puts).with(include('"error":"fail"'))
    end

    it 'provides hint for ConfigurationError' do
      allow(command).to receive(:warn)
      expect { command.call_error(JulesRuby::ConfigurationError.new('api key missing')) }.to raise_error(SystemExit)

      expect(command).to have_received(:warn).with('Error: api key missing')
      expect(command).to have_received(:warn).with('💡 Hint:')
      expect(command).to have_received(:warn).with(include('export JULES_API_KEY='))
    end

    it 'provides hint for AuthenticationError' do
      allow(command).to receive(:warn)
      expect { command.call_error(JulesRuby::AuthenticationError.new('invalid key')) }.to raise_error(SystemExit)

      expect(command).to have_received(:warn).with('Error: invalid key')
      expect(command).to have_received(:warn).with('💡 Hint:')
      expect(command).to have_received(:warn).with(include('export JULES_API_KEY='))
    end
  end
end
