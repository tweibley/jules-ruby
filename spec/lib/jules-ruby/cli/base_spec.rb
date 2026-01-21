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
    let(:shell) { instance_double(Thor::Shell::Basic) }

    before do
      allow(command).to receive(:shell).and_return(shell)
      allow(shell).to receive(:set_color) { |str, _| str } # Simple passthrough mock
      allow(command).to receive(:warn)
    end

    it 'warns with red color and exits' do
      expect { command.call_error(StandardError.new('fail')) }.to raise_error(SystemExit)
      expect(shell).to have_received(:set_color).with('Error: fail', :red)
      expect(command).to have_received(:warn).with('Error: fail')
    end

    it 'outputs JSON error if format is json' do
      allow(command).to receive(:options).and_return({ format: 'json' })
      allow($stdout).to receive(:puts)
      expect { command.call_error(StandardError.new('fail')) }.to raise_error(SystemExit)
      expect($stdout).to have_received(:puts).with(include('"error":"fail"'))
      expect(command).not_to have_received(:warn)
    end

    context 'with known errors' do
      it 'provides a tip for ConfigurationError' do
        error = JulesRuby::ConfigurationError.new('config fail')
        expect { command.call_error(error) }.to raise_error(SystemExit)
        expect(shell).to have_received(:set_color).with(include('Tip: Ensure JULES_API_KEY'), :blue)
        expect(command).to have_received(:warn).with(include('Tip: Ensure JULES_API_KEY'))
      end

      it 'provides a tip for AuthenticationError' do
        error = JulesRuby::AuthenticationError.new('auth fail')
        expect { command.call_error(error) }.to raise_error(SystemExit)
        expect(shell).to have_received(:set_color).with(include('Tip: Check that your API key'), :blue)
      end

      it 'provides a tip for NotFoundError' do
        error = JulesRuby::NotFoundError.new('not found')
        expect { command.call_error(error) }.to raise_error(SystemExit)
        expect(shell).to have_received(:set_color).with(include('Tip: Double check the ID'), :blue)
      end
    end
  end
end
