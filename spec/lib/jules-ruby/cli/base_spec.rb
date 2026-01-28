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
      allow(command).to receive(:warn)
      # Mock shell.set_color to return the message so we can test the content without ANSI codes
      allow(command.shell).to receive(:set_color) { |msg, _| msg }
    end

    it 'warns and exits with red error' do
      expect { command.call_error(StandardError.new('fail')) }.to raise_error(SystemExit)
      expect(command.shell).to have_received(:set_color).with('Error: fail', :red)
      expect(command).to have_received(:warn).with('Error: fail')
    end

    it 'provides hint for AuthenticationError' do
      error = JulesRuby::AuthenticationError.new('fail')
      expect { command.call_error(error) }.to raise_error(SystemExit)
      expect(command.shell).to have_received(:set_color).with(include('Check your API key'), :blue)
      expect(command).to have_received(:warn).with(include('Check your API key'))
    end

    it 'provides hint for NotFoundError' do
      error = JulesRuby::NotFoundError.new('fail')
      expect { command.call_error(error) }.to raise_error(SystemExit)
      expect(command.shell).to have_received(:set_color).with(include('Check ID or URL'), :blue)
    end

    it 'provides hint for RateLimitError' do
      error = JulesRuby::RateLimitError.new('fail')
      expect { command.call_error(error) }.to raise_error(SystemExit)
      expect(command.shell).to have_received(:set_color).with(include('Rate limit exceeded'), :blue)
    end

    it 'outputs JSON error if format is json' do
      allow(command).to receive(:options).and_return({ format: 'json' })
      allow($stdout).to receive(:puts)
      expect { command.call_error(StandardError.new('fail')) }.to raise_error(SystemExit)
      expect($stdout).to have_received(:puts).with(include('"error":"fail"'))
      # Should not print hints or use colors in JSON mode
      expect(command.shell).not_to have_received(:set_color)
    end
  end
end
