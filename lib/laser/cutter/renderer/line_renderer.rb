# frozen_string_literal: true

module Laser
  module Cutter
    module Renderer
      # Strokes one line onto a Prawn document.
      class LineRenderer < Base
        # @return [Geometry::Line] the line to draw
        alias_method :line, :subject

        # @param pdf [Prawn::Document]
        # @return [void]
        def render(pdf = nil)
          pdf.stroke {
            pdf.line([line.p1.x, line.p1.y].map{ |p| p.send(units) },
                     [line.p2.x, line.p2.y].map{ |p| p.send(units) })
          }
        end

        # @return [Geometry::Line] the line itself
        def enclosure
          line
        end
      end
    end
  end
end
