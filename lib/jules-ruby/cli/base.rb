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
            print_error(error)
          end
          exit 1
        end
      end

      no_commands do
        def print_error(error)
          case error
          when JulesRuby::AuthenticationError, JulesRuby::ConfigurationError
            warn shell.set_color("Error: #{error.message}", :red)
            warn shell.set_color('Tip: Check your JULES_API_KEY environment variable or .env file.', :blue)
          when JulesRuby::NotFoundError
            warn shell.set_color("Not Found: #{error.message}", :red)
          when JulesRuby::RateLimitError
            warn shell.set_color("Rate Limit: #{error.message}", :red)
            warn shell.set_color("Tip: You're sending too many requests. Please wait a moment.", :blue)
          else
            warn shell.set_color("Error: #{error.message}", :red)
          end
        end

        def truncate(str, length)
          return '' unless str

          str.length > length ? "#{str[0...(length - 3)]}..." : str
        end
      end
    end
  end
end
