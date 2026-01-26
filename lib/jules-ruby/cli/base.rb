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
            label = shell.set_color('Error:', :red, :bold)
            warn "#{label} #{error.message}"

            hint = case error
                   when JulesRuby::AuthenticationError
                     'Make sure your JULES_API_KEY is set correctly in .env or environment.'
                   when JulesRuby::ConfigurationError
                     'Check your configuration settings.'
                   when JulesRuby::NotFoundError
                     'The requested resource was not found. Check IDs and permissions.'
                   when JulesRuby::RateLimitError
                     'You have hit the rate limit. Please wait before trying again.'
                   end

            warn "#{shell.set_color('Hint:', :blue, :bold)} #{hint}" if hint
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
