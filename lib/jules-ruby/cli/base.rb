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
            header = shell.set_color('Error:', :red, :bold)
            warn "#{header} #{error.message}"

            if (hint = error_hint(error))
              warn ''
              hint_header = shell.set_color('Hint:', :blue, :bold)
              warn "#{hint_header} #{hint}"
            end
          end
          exit 1
        end
      end

      no_commands do
        def error_hint(error)
          case error
          when JulesRuby::ConfigurationError
            cmd = shell.set_color('export JULES_API_KEY=your_key_here', :yellow)
            "Export your API key:\n  #{cmd}\n  Get a key at: https://developers.google.com/jules/api"
          when JulesRuby::AuthenticationError
            'Check your API key in JULES_API_KEY or configuration.'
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
