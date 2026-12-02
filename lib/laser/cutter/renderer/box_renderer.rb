# frozen_string_literal: true

module Laser
  module Cutter
    module Renderer
      # Draws the lines of a box onto a Prawn document.
      class BoxRenderer < Base
        # @return [Box, Sloped::Box] the box to draw
        alias_method :box, :subject

        # @param config [Configuration] the box is built from it by {BoxFactory}
        def initialize(config)
          super
          self.subject = Laser::Cutter::BoxFactory.for(config)
        end

        # Keeps room on the page for a rectangle at the bottom left, such as
        # the settings block.
        #
        # @param rect [Geometry::Rect] in PDF points
        # @return [Geometry::Point] its top right corner, in the units of the box
        def ensure_space_for(rect)
          coords = [rect.p2.x, rect.p2.y].map{ |a| page_manager.value_from_units(a) }
          box.metadata = Geometry::Point.new(coords)
        end

        # @return [Geometry::Rect] the rectangle around every line of the box
        def enclosure
          box.enclosure
        end

        # @return [Array<Geometry::Line>] every line to cut, computed once
        def lines
          @lines ||= box.generate_notches
        end

        # Draws the box, yielding after each line so a caller can count them.
        #
        # @param pdf [Prawn::Document]
        # @yieldparam line [Geometry::Line]
        # @return [Array<Geometry::Line>] the lines
        def render(pdf = nil)
          pdf.line_width = config.stroke.send(units)
          pdf.stroke_color config[:color] || BLACK
          lines.each do |line|
            LineRenderer.new(config, line).render(pdf)
            yield line if block_given?
          end
        end
      end
    end
  end
end
