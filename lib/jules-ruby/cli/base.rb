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
            if respond_to?(:shell)
              warn shell.set_color("Error: #{error.message}", :red)
            else
              warn "Error: #{error.message}"
            end

            configuration_help(error)
          end
          exit 1
        end
      end

      no_commands do
        def configuration_help(error)
          return unless error.is_a?(JulesRuby::ConfigurationError)

          warn ''
          msg = <<~MSG.chomp
            Tip: You can get your API key from https://developers.google.com/jules/api
                 Then run: export JULES_API_KEY=your_key
          MSG

          if respond_to?(:shell)
            warn shell.set_color(msg, :blue)
          else
            warn msg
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
