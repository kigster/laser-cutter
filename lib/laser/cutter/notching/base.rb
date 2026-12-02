# frozen_string_literal: true

module Laser
  module Cutter
    module Notching
      # The base of a notching strategy for one {Edge}.
      class Base
        # @!attribute [rw] edge
        #   @return [Edge] the side to notch
        attr_accessor :edge

        # @param edge [Edge] the side to notch
        def initialize(edge)
          @edge = edge
        end

        # Each strategy implements it.
        #
        # @return [Array<Geometry::Line>] the notched path
        # @raise [RuntimeError] when the strategy does not implement it
        def notches
          raise 'Abstract method'
        end
      end
    end
  end
end
