# frozen_string_literal: true

module Laser
  module Cutter
    module Renderer
      # Strokes the four sides of a rectangle onto a Prawn document.
      class RectRenderer < Base
        # @return [Geometry::Rect] the rectangle to draw
        alias_method :rect, :subject

        # @param pdf [Prawn::Document]
        # @return [Array<Geometry::Line>] the sides
        def render(pdf)
          rect.sides.each do |side|
            LineRenderer.new(config, side).render(pdf)
          end
        end
      end
    end
  end
end
