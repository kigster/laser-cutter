# frozen_string_literal: true

module Laser
  module Cutter
    module Renderer
      # The base of every renderer: it holds the settings and the thing it
      # draws, its subject.
      class Base
        # The color of the lines to cut.
        BLACK = "000000"
        # The color of the settings block.
        BLUE = "0070E0"

        # @!attribute [rw] config
        #   @return [Configuration] the settings
        # @!attribute [rw] subject
        #   @return [Object, nil] what is drawn: a box, a line or a rectangle
        # @!attribute [rw] enclosure
        #   @return [Geometry::Rect, nil] the rectangle around what is drawn
        # @!attribute [rw] page_manager
        #   @return [PageManager] converts PDF points into the units of the settings
        attr_accessor :config, :subject, :enclosure, :page_manager

        # @param config [Configuration]
        # @param subject [Object, nil] what to draw
        def initialize(config, subject = nil)
          self.config = config
          self.subject = subject
          self.page_manager = Laser::Cutter::PageManager.new(config.units)
        end

        # Writes the document to config.file, yielding after each line drawn.
        #
        # @yieldparam line [Geometry::Line]
        # @return [Integer] the number of bytes written
        def render(&)
          File.binwrite(config.file, document(&))
        end

        # @return [String] the document, yielding after each line drawn
        # @raise [RuntimeError] when the renderer does not implement it
        def document
          raise 'Abstract method'
        end

        # @return [Symbol] :in or :mm
        def units
          config.units.to_sym
        end
      end
    end
  end
end
