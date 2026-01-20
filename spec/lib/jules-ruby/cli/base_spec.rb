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
    it 'warns and exits with color' do
      allow(command).to receive(:warn)
      expect { command.call_error(StandardError.new('fail')) }.to raise_error(SystemExit)
      expect(command).to have_received(:warn).with(include('Error:').and(include('fail')))
    end

    it 'provides a hint for AuthenticationError' do
      allow(command).to receive(:warn)
      error = JulesRuby::AuthenticationError.new('Invalid key')
      expect { command.call_error(error) }.to raise_error(SystemExit)
      expect(command).to have_received(:warn).with(include('Error:').and(include('Invalid key')))
      expect(command).to have_received(:warn).with(include('Tip:').and(include('Check that your API key is valid')))
    end

    it 'provides a hint for NotFoundError' do
      allow(command).to receive(:warn)
      error = JulesRuby::NotFoundError.new('Missing')
      expect { command.call_error(error) }.to raise_error(SystemExit)
      expect(command).to have_received(:warn).with(include('Tip:').and(include('Check if the ID or resource name is correct')))
    end

    it 'provides a hint for ConfigurationError' do
      allow(command).to receive(:warn)
      error = JulesRuby::ConfigurationError.new('Bad config')
      expect { command.call_error(error) }.to raise_error(SystemExit)
      expect(command).to have_received(:warn).with(include('Tip:').and(include('Export JULES_API_KEY=your_key')))
    end

    it 'outputs JSON error if format is json' do
      allow(command).to receive(:options).and_return({ format: 'json' })
      allow($stdout).to receive(:puts)
      expect { command.call_error(StandardError.new('fail')) }.to raise_error(SystemExit)
      expect($stdout).to have_received(:puts).with(include('"error":"fail"'))
    end
  end
end
