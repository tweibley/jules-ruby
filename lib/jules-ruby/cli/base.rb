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
            warn "Error: #{error.message}"
            if (hint = error_hint(error))
              warn shell.set_color("Tip: #{hint}", :blue)
            end
          end
          exit 1
        end
      end

      no_commands do
        def truncate(str, length)
          return '' unless str

          str.length > length ? "#{str[0...(length - 3)]}..." : str
        end

        def error_hint(error)
          case error
          when JulesRuby::ConfigurationError
            'Export JULES_API_KEY=<your-key> or check your configuration.'
          when JulesRuby::AuthenticationError
            'Check that your API key is valid.'
          when JulesRuby::NotFoundError
            'Check that the ID or resource exists.'
          end
        end
      end
    end
  end
end
