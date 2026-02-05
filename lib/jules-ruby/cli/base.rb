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
            exit 1
          end

          case error
          when JulesRuby::NotFoundError
            warn "#{shell.set_color('Not Found:', :red, :bold)} #{error.message}"
          when JulesRuby::AuthenticationError
            warn "#{shell.set_color('Authentication Failed:', :red, :bold)} #{error.message}"
            warn shell.set_color('Hint: Check your JULES_API_KEY environment variable.', :blue)
          when JulesRuby::RateLimitError
            warn "#{shell.set_color('Rate Limit Exceeded:', :red, :bold)} #{error.message}"
            warn shell.set_color('Hint: Please wait a moment before trying again.', :blue)
          else
            warn "#{shell.set_color('Error:', :red, :bold)} #{error.message}"
          end
          warn '' # specific spacing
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
