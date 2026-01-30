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
      # Mock set_color to return the string itself to simplify assertions
      allow(command.shell).to receive(:set_color) { |str, _| str }
      allow(command).to receive(:warn)
    end

    it 'warns with color and exits' do
      expect { command.call_error(StandardError.new('fail')) }.to raise_error(SystemExit)
      expect(command.shell).to have_received(:set_color).with('Error: fail', :red)
      expect(command).to have_received(:warn).with('Error: fail')
    end

    it 'provides hint for AuthenticationError' do
      error = JulesRuby::AuthenticationError.new('auth failed')
      expect { command.call_error(error) }.to raise_error(SystemExit)
      expect(command.shell).to have_received(:set_color).with('Error: auth failed', :red)
      expect(command.shell).to have_received(:set_color).with(include('check your JULES_API_KEY'), :blue)
      expect(command).to have_received(:warn).with(include('check your JULES_API_KEY'))
    end

    it 'outputs JSON error if format is json' do
      allow(command).to receive(:options).and_return({ format: 'json' })
      allow($stdout).to receive(:puts)
      expect { command.call_error(StandardError.new('fail')) }.to raise_error(SystemExit)
      expect($stdout).to have_received(:puts).with(include('"error":"fail"'))
    end
  end
end
