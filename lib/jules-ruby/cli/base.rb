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
            header = shell.set_color('Error:', :red, :bold)
            warn "#{header} #{error.message}"

            if (hint = error_hint(error))
              hint_label = shell.set_color('Hint:', :blue, :bold)
              warn "#{hint_label} #{hint}"
            end
          end
          exit 1
        end

        def error_hint(error)
          case error
          when JulesRuby::AuthenticationError
            'Check your API key. You can find it at https://developers.google.com/jules/api'
          when JulesRuby::ConfigurationError
            'Ensure JULES_API_KEY is set in your environment or .env file'
          when JulesRuby::NotFoundError
            'Check the ID or URL you provided'
          when JulesRuby::RateLimitError
            'Please wait a moment before trying again'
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
