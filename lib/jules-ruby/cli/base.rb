# frozen_string_literal: true

require 'thor'
require 'json'
require 'time'
require 'jules-ruby/errors'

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
            warn shell.set_color("Error: #{error.message}", :red)

            if error.is_a?(JulesRuby::ConfigurationError) || error.is_a?(JulesRuby::AuthenticationError)
              warn ''
              warn shell.set_color('💡 Hint:', :blue)
              warn '  You can set the API key using an environment variable:'
              warn '  export JULES_API_KEY=your_api_key_here'
              warn ''
              warn '  Or create a .env file in your project root:'
              warn '  JULES_API_KEY=your_api_key_here'
            end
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
