# frozen_string_literal: true

module Laser
  module Cutter
    module Geometry
      # The base of a shape that sits at a position and can be moved there.
      class Shape
        # @!attribute [rw] name
        #   @return [String, Symbol, nil] the name of the shape, such as the face of a box
        attr_accessor :position, :name

        # @return [Point] where the shape sits, the origin until set
        def position
          @position ||= Point.new(0, 0)
        end

        # @param value [Float] the new x of the position
        # @return [Float] the value
        def x=(value)
          position.x = value
        end

        # @return [Float] the x of the position
        def x
          position.x
        end

        # @param value [Float] the new y of the position
        # @return [Float] the value
        def y=(value)
          position.y = value
        end

        # @return [Float] the y of the position
        def y
          position.y
        end

        # Moves the shape so that its position is the point.
        #
        # @param new_point [Point]
        # @return [Shape] self
        def move_to(new_point)
          self.position = new_point
          relocate!
          self
        end

        # Moves the shape's own coordinates to its position. Each shape
        # implements it.
        #
        # @return [void]
        # @raise [RuntimeError] when the shape does not implement it
        def relocate!
          raise 'Abstract method'
        end
      end
    end
  end
end
