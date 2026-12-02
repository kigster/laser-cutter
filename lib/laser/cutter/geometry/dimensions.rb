# frozen_string_literal: true

module Laser
  module Cutter
    # Unitless planar geometry: points, lines, rectangles and closed loops.
    module Geometry
      # The width, height and depth of a box, written as "WxHxD".
      class Dimensions < Tuple
        # @return [Float] the width
        def w
          coords.[](0)
        end

        # @return [Float] the height
        def h
          coords.[](1)
        end

        # @return [Float] the depth
        def d
          coords.[](2)
        end

        # @return [String] the separator between the values in a String
        def separator
          'x'
        end

        # @return [Array<Symbol>] the keys a Hash of dimensions uses
        def hash_keys
          [:w, :h, :d]
        end
      end
    end
  end
end
