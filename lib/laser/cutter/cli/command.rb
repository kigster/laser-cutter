# frozen_string_literal: true

module Laser
  module Cutter
    module CLI
      # What every command inherits: the ui helpers, and the flags they all share.
      class Command < Dry::CLI::Command
        include Dry::CLI::UI

        # Cells in a progress bar.
        BAR_WIDTH = 60

        # Gives every command the -v, --verbose flag.
        #
        # @param subclass [Class] the new command
        # @return [void]
        def self.inherited(subclass)
          super

          # Add --verbose flag to the command, but at the very end of the class definition.
          trace = TracePoint.new(:end) do |tp|
            # skip nested classes closing inside the body
            next unless tp.self == subclass

            # disable the trace point
            trace.disable

            # add the verbose option to the subclass as the last option
            subclass.class_exec { finalize!(subclass) }
          end
          trace.enable(target_thread: Thread.current)
        end

        def self.finalize!(subclass)
          subclass.option :verbose, type: :boolean, default: false, aliases: ['-v'],
                                    desc: 'Print the configuration, and the full backtrace on failure'
        end

        # Boxes are as wide as help is.
        #
        # @return [Dry::CLI::UI::Console]
        def ui
          @ui ||= CLI.console(out: out, err: err)
        end

        # A green bar of BAR_WIDTH cells, or fewer when the terminal is narrower.
        #
        # @param label [String]
        # @param total [Integer]
        # @yieldparam bar [#advance]
        # @return [Object] what the block returns
        def progress(label, total:, &)
          Dry::CLI::UI::Console
            .new(out: out, err: err, box_width: CLI.help_width, width: progress_width(label))
            .progress(label, total: total, color: :green, &)
        end

        private

        # dry-cli-ui sizes a bar as the terminal width less the label and the
        # counters around it, so the bar is capped by capping that width.
        #
        # @param label [String]
        # @return [Integer] the width to give the console
        def progress_width(label)
          wanted = BAR_WIDTH + label.length + Dry::CLI::UI::Widgets::Progress::CHROME
          err.respond_to?(:tty?) && err.tty? ? [wanted, TTY::Screen.width].min : wanted
        end
      end
    end
  end
end
