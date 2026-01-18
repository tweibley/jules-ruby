# frozen_string_literal: true

require 'thor'
require 'json'
require 'time'
require_relative '../errors'

module JulesRuby
  module Commands
    # Base class for CLI subcommands with shared helper methods
    class Base < Thor
      # Helper to define the common format option
      def self.format_option
        method_option :format, type: :string, default: 'table', enum: %w[table json], desc: 'Output format'
      end

      no_commands do
        def client
          @client ||= JulesRuby::Client.new
        end

        def error_exit(error)
          if options[:format] == 'json'
            puts JSON.generate({ error: error.message })
          else
            warn shell.set_color("Error: #{error.message}", :red)
            print_error_hints(error)
          end
          exit 1
        end

        def truncate(str, length)
          return '' unless str

          str.length > length ? "#{str[0...(length - 3)]}..." : str
        end
      end

      no_commands do
        def print_error_hints(error)
          case error
          when JulesRuby::ConfigurationError
            print_configuration_hint
          when JulesRuby::AuthenticationError
            print_authentication_hint
          end
        end

        def print_configuration_hint
          warn ''
          warn shell.set_color('Tip: You can set the API key using the environment variable:', :blue)
          warn shell.set_color('     export JULES_API_KEY=your_key_here', :bold)
          warn ''
          warn shell.set_color('     Get your API key at: https://developers.google.com/jules', :blue)
        end

        def print_authentication_hint
          warn ''
          warn shell.set_color('Tip: Check if your API key is valid.', :blue)
        end
      end
    end
  end
end
