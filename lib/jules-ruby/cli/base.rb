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
            header, hint = error_details(error)

            warn "#{shell.set_color(header, :red, :bold)} #{error.message}"
            warn shell.set_color("Tip: #{hint}", :blue) if hint
            warn ''
          end
          exit 1
        end
      end

      no_commands do
        def error_details(error)
          case error
          when JulesRuby::AuthenticationError
            ['Authentication Failed:', 'Check your JULES_API_KEY environment variable or .env file.']
          when JulesRuby::NotFoundError
            ['Not Found:', "Check that the ID is correct. Use 'jules-ruby sessions list' to see available items."]
          when JulesRuby::RateLimitError
            ['Rate Limit Exceeded:', 'Please wait a moment before trying again.']
          when JulesRuby::ConfigurationError
            ['Configuration Error:', "Run 'jules-ruby help' for configuration instructions."]
          else
            ['Error:', nil]
          end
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
