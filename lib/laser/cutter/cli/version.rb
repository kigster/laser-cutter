# frozen_string_literal: true

module Laser
  module Cutter
    module CLI
      # The version command: prints the version of the gem.
      class Version < Command
        desc 'Print the version'

        # @return [void]
        def call(**)
          out.puts Laser::Cutter::VERSION
        end
      end
    end
  end
end
