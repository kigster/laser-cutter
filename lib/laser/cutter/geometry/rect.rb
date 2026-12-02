# frozen_string_literal: true

module Laser
  module Cutter
    module Geometry
      # An axis-aligned rectangle, given by two opposite corners: p1, the
      # lesser, and p2. It keeps its four vertices and sides up to date.
      class Rect < Line
        # @!attribute [rw] sides
        #   @return [Array<Line>] the four sides, counter-clockwise from p1
        # @!attribute [rw] vertices
        #   @return [Array<Point>] the four corners, counter-clockwise from p1
        attr_accessor :sides, :vertices

        # @param p1 [Point] one corner
        # @param p2 [Point] the opposite corner
        # @return [Rect]
        def self.[](p1, p2)
          Rect.new(p1, p2)
        end

        # @param point [Point] the corner with the least x and y
        # @param w [Float] the width
        # @param h [Float] the height
        # @param name [String, Symbol, nil]
        # @return [Rect]
        def self.create(point, w, h, name = nil)
          r = Rect.new(point, Point[point.x + w, point.y + h])
          r.name = name
          r
        end

        # @param line [Line] its ends become opposite corners
        # @return [Rect]
        def self.from_line(line)
          Rect.new(line.p1, line.p2)
        end

        # Takes whatever {Line#initialize} takes.
        def initialize(*)
          super
          relocate!
        end

        # Moves the rectangle to its position and rebuilds its vertices and
        # sides.
        #
        # @return [Rect] self
        def relocate!
          super
          self.vertices = []
          vertices << p1
          vertices << p1.plus(w, 0)
          vertices << p2
          vertices << p1.plus(0, h)
          self.sides = []
          vertices.each_with_index do |v, index|
            sides << Line.new(v, vertices[(index + 1) % vertices.size])
          end
          self
        end

        # @return [Float] the width
        def w
          p2.x - p1.x
        end

        # @return [Float] the height
        def h
          p2.y - p1.y
        end

        # @return [String] the size and the position
        def to_s
          "#{sprintf '%3d', w}(w)x#{sprintf '%3d', h}(h) @ #{position}"
        end

        # @return [Array<Array<Float>>] both corners, as [[x1, y1], [x2, y2]]
        def to_a
          [[p1.x, p1.y], [p2.x, p2.y]]
        end
      end
    end
  end
end
