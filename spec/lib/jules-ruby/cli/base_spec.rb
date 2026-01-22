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
    it 'warns and exits with colored error' do
      allow(command).to receive(:warn)
      shell_mock = instance_double(Thor::Shell::Basic)
      allow(command).to receive(:shell).and_return(shell_mock)
      allow(shell_mock).to receive(:set_color).with('Error:', :red).and_return('RED_ERROR:')

      expect { command.call_error(StandardError.new('fail')) }.to raise_error(SystemExit)
      expect(command).to have_received(:warn).with('RED_ERROR: fail')
    end

    it 'provides hint for ConfigurationError' do
      # We need to define the error class if not loaded, but spec_helper usually loads it
      # Assuming spec_helper loads jules-ruby which has ConfigurationError

      allow(command).to receive(:warn)
      shell_mock = instance_double(Thor::Shell::Basic)
      allow(command).to receive(:shell).and_return(shell_mock)
      allow(shell_mock).to receive(:set_color).with('Error:', :red).and_return('RED_ERROR:')
      allow(shell_mock).to receive(:set_color).with(/Hint:/, :blue).and_return('BLUE_HINT')

      error = JulesRuby::ConfigurationError.new('config fail')
      expect { command.call_error(error) }.to raise_error(SystemExit)

      expect(command).to have_received(:warn).with('RED_ERROR: config fail')
      expect(command).to have_received(:warn).with('BLUE_HINT')
    end

    it 'outputs JSON error if format is json' do
      allow(command).to receive(:options).and_return({ format: 'json' })
      allow($stdout).to receive(:puts)
      expect { command.call_error(StandardError.new('fail')) }.to raise_error(SystemExit)
      expect($stdout).to have_received(:puts).with(include('"error":"fail"'))
    end
  end
end
