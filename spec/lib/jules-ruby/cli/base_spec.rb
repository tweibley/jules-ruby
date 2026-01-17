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
      # set_color might return plain text in test env, or formatted. We match loosely.
      expect(command).to have_received(:warn).with(/Error:.*fail/)
    end

    it 'outputs JSON error if format is json' do
      allow(command).to receive(:options).and_return({ format: 'json' })
      allow($stdout).to receive(:puts)
      expect { command.call_error(StandardError.new('fail')) }.to raise_error(SystemExit)
      expect($stdout).to have_received(:puts).with(include('"error":"fail"'))
    end

    context 'with ConfigurationError' do
      it 'shows a hint' do
        allow(command).to receive(:warn)
        error = JulesRuby::ConfigurationError.new('config fail')
        expect { command.call_error(error) }.to raise_error(SystemExit)

        expect(command).to have_received(:warn).with(/Error:.*config fail/)
        expect(command).to have_received(:warn).with(/Hint:/)
        expect(command).to have_received(:warn).with(/Export your API key/)
      end
    end

    context 'with AuthenticationError' do
      it 'shows a hint' do
        allow(command).to receive(:warn)
        error = JulesRuby::AuthenticationError.new('auth fail')
        expect { command.call_error(error) }.to raise_error(SystemExit)

        expect(command).to have_received(:warn).with(/Error:.*auth fail/)
        expect(command).to have_received(:warn).with(/Hint:/)
        expect(command).to have_received(:warn).with(/Check your API key/)
      end
    end
  end
end
