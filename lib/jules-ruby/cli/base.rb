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
            warn shell.set_color("Error: #{error.message}", :red)

            hint = error_hint(error)
            if hint
              warn ''
              warn shell.set_color(hint, :blue)
            end
          end
          exit 1
        end

        def error_hint(error)
          case error
          when JulesRuby::ConfigurationError
            'Tip: Ensure JULES_API_KEY is set in your environment or .env file.'
          when JulesRuby::AuthenticationError
            'Tip: Check that your API key is valid.'
          when JulesRuby::NotFoundError
            'Tip: Double check the ID or resource name.'
          end
        rescue NameError
          # In case error classes are not loaded
          nil
        end

        def truncate(str, length)
          return '' unless str

          str.length > length ? "#{str[0...(length - 3)]}..." : str
        end
      end
    end
  end
end
