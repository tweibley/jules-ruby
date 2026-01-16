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

    it 'provides actionable guidance for ConfigurationError' do
      # Force shell to be nil to test plain text output path
      allow(command).to receive(:respond_to?).with(:shell).and_return(false)
      allow(command).to receive(:warn)

      expect { command.call_error(JulesRuby::ConfigurationError.new('API key missing')) }
        .to raise_error(SystemExit)

      expect(command).to have_received(:warn).with('Error: API key missing')
      expect(command).to have_received(:warn).with(include('Tip: You can get your API key'))
    end

    it 'uses color when shell is available' do
      shell_mock = instance_double(Thor::Shell::Color)
      allow(command).to receive(:shell).and_return(shell_mock)
      allow(shell_mock).to receive(:set_color).and_return('colored message')
      allow(command).to receive(:warn)

      expect { command.call_error(StandardError.new('fail')) }.to raise_error(SystemExit)
      expect(shell_mock).to have_received(:set_color).with('Error: fail', :red)
      expect(command).to have_received(:warn).with('colored message')
    end

    it 'provides colored guidance for ConfigurationError' do
      shell_mock = instance_double(Thor::Shell::Color)
      allow(command).to receive(:shell).and_return(shell_mock)
      allow(shell_mock).to receive(:set_color).and_return('colored message')
      allow(command).to receive(:warn)

      expect { command.call_error(JulesRuby::ConfigurationError.new('API key missing')) }
        .to raise_error(SystemExit)

      expect(shell_mock).to have_received(:set_color).with('Error: API key missing', :red)
      expect(shell_mock).to have_received(:set_color).with(include('Tip: You can get your API key'), :blue)
      expect(command).to have_received(:warn).with('colored message').at_least(:once)
    end
  end
end
