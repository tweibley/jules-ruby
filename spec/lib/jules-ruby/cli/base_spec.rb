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
      # Mock shell.set_color to return the text without ANSI codes
      allow(command.shell).to receive(:set_color) { |text, _color| text }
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

    it 'provides hints for configuration errors' do
      allow(command).to receive(:warn)
      expect { command.call_error(JulesRuby::ConfigurationError.new('bad config')) }
        .to raise_error(SystemExit)
      expect(command).to have_received(:warn).with('Error: bad config')
      expect(command).to have_received(:warn).with(/Tip: Check your JULES_API_KEY/)
    end

    it 'provides hints for rate limit errors' do
      allow(command).to receive(:warn)
      expect { command.call_error(JulesRuby::RateLimitError.new('slow down')) }
        .to raise_error(SystemExit)
      expect(command).to have_received(:warn).with('Rate Limit: slow down')
      expect(command).to have_received(:warn).with(/Tip: You're sending too many requests/)
    end
  end
end
