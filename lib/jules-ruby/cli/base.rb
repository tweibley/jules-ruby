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
            error_label = shell.set_color('Error:', :red, :bold)
            warn "#{error_label} #{error.message}"

            if (hint = error_hint(error))
              hint_label = shell.set_color('Tip:', :blue, :bold)
              warn "#{hint_label} #{hint}"
            end
          end
          exit 1
        end

        def error_hint(error)
          case error
          when JulesRuby::ConfigurationError
            'Export JULES_API_KEY=your_key or configure via JulesRuby.configure'
          when JulesRuby::AuthenticationError
            'Check that your API key is valid and active.'
          when JulesRuby::NotFoundError
            'Check if the ID or resource name is correct.'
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
