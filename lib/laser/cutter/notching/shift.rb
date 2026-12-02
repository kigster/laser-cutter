# frozen_string_literal: true

module Laser
  module Cutter
    module Notching
      # One step of a notched path: delta along one axis, x (0) or y (1),
      # forwards (1) or backwards (-1).
      Shift = Struct.new(:delta, :direction, :dim_index) do
        # @param point [Geometry::Point]
        # @return [Geometry::Point] the point one step on
        def next_point_after(point)
          p = point.clone
          shift = []
          shift[dim_index] = delta * direction
          shift[(dim_index + 1) % 2] = 0
          p.plus(*shift)
        end
      end
    end
  end
end
