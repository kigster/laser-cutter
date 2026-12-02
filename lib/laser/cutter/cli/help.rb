# frozen_string_literal: true

module Laser
  module Cutter
    module CLI
      # The help command: help for the program, or for one command.
      class Help < Command
        desc 'Show help, for the program or for one command'

        argument :command, required: false, desc: 'The command to explain'

        example ['', 'generate']

        # Asks dry-cli for the help it prints on --help, which exits by itself.
        #
        # @param command [String, nil] the command to explain; nil for the program
        # @return [void]
        def call(command: nil, **)
          Dry::CLI.new(CLI).call(arguments: [command, '--help'].compact, out: out, err: err)
        end
      end
    end
  end
end
