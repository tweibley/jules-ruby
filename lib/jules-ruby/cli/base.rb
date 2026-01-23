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

        def truncate(str, length)
          return '' unless str

          str.length > length ? "#{str[0...(length - 3)]}..." : str
        end
      end

      no_commands do
        def error_exit(error)
          if options[:format] == 'json'
            puts JSON.generate({ error: error.message })
          else
            warn shell.set_color("Error: #{error.message}", :red)
            if (hint = error_hint(error))
              warn shell.set_color("Tip: #{hint}", :blue)
            end
          end
          exit 1
        end

        def error_hint(error)
          case error
          when JulesRuby::ConfigurationError
            'Set the JULES_API_KEY environment variable.'
          when JulesRuby::AuthenticationError
            'Verify your API key in JULES_API_KEY environment variable.'
          end
        end
      end
    end
  end
end
