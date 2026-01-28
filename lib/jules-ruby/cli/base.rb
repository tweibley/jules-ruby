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
      end

      no_commands do
        def error_exit(error)
          if options[:format] == 'json'
            puts JSON.generate({ error: error.message })
          else
            warn shell.set_color("Error: #{error.message}", :red)

            hint = case error
                   when JulesRuby::AuthenticationError
                     'Check your API key in .env or configuration.'
                   when JulesRuby::ConfigurationError
                     'Missing required configuration.'
                   when JulesRuby::NotFoundError
                     'The resource was not found. Check ID or URL.'
                   when JulesRuby::RateLimitError
                     'Rate limit exceeded. Please try again later.'
                   end

            if hint
              warn shell.set_color("Hint: #{hint}", :blue)
              warn ''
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
      end
    end
  end
end
