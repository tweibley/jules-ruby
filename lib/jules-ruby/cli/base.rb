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
            message = "Error: #{error.message}"
            hint = nil

            case error
            when JulesRuby::AuthenticationError
              hint = "Please check your API key in .env or JULES_API_KEY environment variable."
            when JulesRuby::ConfigurationError
              hint = "Please check your configuration settings."
            when JulesRuby::NotFoundError
              hint = "Please check the ID or name and try again."
            when JulesRuby::RateLimitError
              hint = "Rate limit exceeded. Please wait a moment before trying again."
            end

            warn shell.set_color(message, :red)
            warn shell.set_color("Tip: #{hint}", :blue) if hint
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
