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
      # Mock set_color to return plain string for easier assertion
      allow(command.shell).to receive(:set_color).and_return('Error: fail')

      expect { command.call_error(StandardError.new('fail')) }.to raise_error(SystemExit)
      expect(command).to have_received(:warn).with('Error: fail')
    end

    context 'with ConfigurationError' do
      it 'provides helpful hints' do
        allow(command).to receive(:warn)
        # Mock set_color to verify it is called with correct colors
        allow(command.shell).to receive(:set_color).with(/Error:/, :red).and_return('Error: fail')
        allow(command.shell).to receive(:set_color).with(/export/, :blue).and_return('export CMD')
        allow(command.shell).to receive(:set_color).with(/http/, :blue, :underline).and_return('http://link')

        error = JulesRuby::ConfigurationError.new('fail')
        expect { command.call_error(error) }.to raise_error(SystemExit)

        expect(command).to have_received(:warn).with('Error: fail')
        expect(command).to have_received(:warn).with(/Tip: You can export/)
        expect(command).to have_received(:warn).with('export CMD')
        expect(command).to have_received(:warn).with(%r{Get your API key at:.*http://link})
      end
    end

    it 'outputs JSON error if format is json' do
      allow(command).to receive(:options).and_return({ format: 'json' })
      allow($stdout).to receive(:puts)
      expect { command.call_error(StandardError.new('fail')) }.to raise_error(SystemExit)
      expect($stdout).to have_received(:puts).with(include('"error":"fail"'))
    end
  end
end
