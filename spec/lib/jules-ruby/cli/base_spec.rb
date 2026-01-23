# frozen_string_literal: true

require 'spec_helper'
require 'jules-ruby/cli/base'
require 'jules-ruby/errors'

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
    end

    it 'warns error in red and exits' do
      allow(command.shell).to receive(:set_color).with(anything, :red).and_return('RED_ERROR')

      expect { command.call_error(StandardError.new('fail')) }.to raise_error(SystemExit)
      expect(command.shell).to have_received(:set_color).with('Error: fail', :red)
      expect(command).to have_received(:warn).with('RED_ERROR')
    end

    context 'with ConfigurationError' do
      it 'warns error in red and tip in blue' do
        allow(command.shell).to receive(:set_color).with(anything, :red).and_return('RED_ERROR')
        allow(command.shell).to receive(:set_color).with(anything, :blue).and_return('BLUE_TIP')

        err = JulesRuby::ConfigurationError.new('config fail')
        expect { command.call_error(err) }.to raise_error(SystemExit)

        expect(command.shell).to have_received(:set_color).with('Error: config fail', :red)
        expect(command.shell).to have_received(:set_color)
          .with('Tip: Set the JULES_API_KEY environment variable.', :blue)
        expect(command).to have_received(:warn).with('RED_ERROR')
        expect(command).to have_received(:warn).with('BLUE_TIP')
      end
    end

    context 'with AuthenticationError' do
      it 'warns error in red and tip in blue' do
        allow(command.shell).to receive(:set_color).with(anything, :red).and_return('RED_ERROR')
        allow(command.shell).to receive(:set_color).with(anything, :blue).and_return('BLUE_TIP')

        err = JulesRuby::AuthenticationError.new('auth fail')
        expect { command.call_error(err) }.to raise_error(SystemExit)

        expect(command.shell).to have_received(:set_color).with('Error: auth fail', :red)
        expect(command.shell).to have_received(:set_color)
          .with('Tip: Verify your API key in JULES_API_KEY environment variable.', :blue)
        expect(command).to have_received(:warn).with('RED_ERROR')
        expect(command).to have_received(:warn).with('BLUE_TIP')
      end
    end

    it 'outputs JSON error if format is json without tips' do
      allow(command).to receive(:options).and_return({ format: 'json' })
      allow($stdout).to receive(:puts)
      allow(command.shell).to receive(:set_color) # Should not be called

      expect { command.call_error(StandardError.new('fail')) }.to raise_error(SystemExit)

      expect($stdout).to have_received(:puts).with(include('"error":"fail"'))
      expect(command).not_to have_received(:warn)
      expect(command.shell).not_to have_received(:set_color)
    end
  end
end
