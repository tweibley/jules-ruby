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
      # Mock shell.set_color to return the text directly for easier assertion
      allow(command.shell).to receive(:set_color) { |text, *_args| text }
    end

    context 'with generic error' do
      it 'warns with Error prefix and exits' do
        expect { command.call_error(StandardError.new('fail')) }.to raise_error(SystemExit)
        expect(command).to have_received(:warn).with('Error: fail')
      end
    end

    context 'with NotFoundError' do
      it 'warns with Not Found prefix' do
        err = JulesRuby::NotFoundError.new('item not found')
        expect { command.call_error(err) }.to raise_error(SystemExit)
        expect(command).to have_received(:warn).with('Not Found: item not found')
      end
    end

    context 'with AuthenticationError' do
      it 'warns with Authentication Failed prefix and hint' do
        err = JulesRuby::AuthenticationError.new('bad key')
        expect { command.call_error(err) }.to raise_error(SystemExit)
        expect(command).to have_received(:warn).with('Authentication Failed: bad key')
        expect(command).to have_received(:warn).with('Hint: Check your JULES_API_KEY environment variable.')
      end
    end

    context 'with RateLimitError' do
      it 'warns with Rate Limit prefix and hint' do
        err = JulesRuby::RateLimitError.new('slow down')
        expect { command.call_error(err) }.to raise_error(SystemExit)
        expect(command).to have_received(:warn).with('Rate Limit Exceeded: slow down')
        expect(command).to have_received(:warn).with('Hint: Please wait a moment before trying again.')
      end
    end

    context 'with json format' do
      it 'outputs JSON error' do
        allow(command).to receive(:options).and_return({ format: 'json' })
        allow($stdout).to receive(:puts)
        expect { command.call_error(StandardError.new('fail')) }.to raise_error(SystemExit)
        expect($stdout).to have_received(:puts).with(include('"error":"fail"'))
        expect(command).not_to have_received(:warn)
      end
    end
  end
end
