# frozen_string_literal: true

module Laser
  module Cutter
    module Geometry
      # A point in the plane, given by its x and y.
      class Point < Tuple
        # @param array [Array] whatever {Tuple#initialize} accepts
        # @return [Point]
        def self.[](*array)
          Point.new(*array)
        end
      end
    end
  end
end
