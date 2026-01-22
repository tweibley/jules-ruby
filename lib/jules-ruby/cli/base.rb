# frozen_string_literal: true

require 'thor'
require 'json'
require 'time'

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
            warn "#{shell.set_color('Error:', :red)} #{error.message}"

            if defined?(JulesRuby::ConfigurationError) && error.is_a?(JulesRuby::ConfigurationError)
              warn shell.set_color('Hint: Check that JULES_API_KEY is set in your environment or .env file.', :blue)
            elsif defined?(JulesRuby::AuthenticationError) && error.is_a?(JulesRuby::AuthenticationError)
              warn shell.set_color('Hint: Verify your API key is correct.', :blue)
            end
          end
          exit 1
        end

        def truncate(str, length)
          return '' unless str

          str.length > length ? "#{str[0...(length - 3)]}..." : str
        end
      end
    end
  end
end
