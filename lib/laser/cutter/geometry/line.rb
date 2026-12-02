# frozen_string_literal: true

module Laser
  module Cutter
    module Geometry
      # A straight line between two points. Two lines are equal whichever
      # way they run.
      class Line < Shape
        # @param array [Array] whatever {#initialize} accepts
        # @return [Line]
        def self.[](*array)
          new(*array)
        end

        # @!attribute [rw] p1
        #   @return [Point] where the line starts
        # @!attribute [rw] p2
        #   @return [Point] where the line ends
        attr_accessor :p1, :p2

        # @param point1 [Point, Hash] where the line starts, or a Hash with
        #   :from and :to, each anything {Point} accepts
        # @param point2 [Point, nil] where the line ends, unless point1 is a Hash
        # @raise [RuntimeError] when a point is missing
        def initialize(point1, point2 = nil)
          if point1.is_a?(Hash)
            options = point1
            self.p1 = Point.new(options[:from])
            self.p2 = Point.new(options[:to])
          else
            self.p1 = point1.clone
            self.p2 = point2.clone
          end
          self.position = p1.clone
          raise 'Both points are required for line definition' unless p1 && p2
        end

        # @param another [Line]
        # @return [Boolean] whether both lines lie on one horizontal or vertical
        #   line and share at least a point
        def overlaps?(another)
          xs, ys = sorted_coords(another)
          return false unless xs.all?{ |x| x == xs[0] } || ys.all?{ |y| y == ys[0] }
          return false if xs.first[1] < xs.last[0] || xs.first[0] > xs.last[1]
          return false if ys.first[1] < ys.last[0] || ys.first[0] > ys.last[1]

          true
        end

        # @param another [Line]
        # @return [Array(Array, Array)] the x and then the y ranges of both lines,
        #   each range sorted
        def sorted_coords(another)
          xs = [[p1.x, p2.x].sort, [another.p1.x, another.p2.x].sort]
          ys = [[p1.y, p2.y].sort, [another.p1.y, another.p2.y].sort]
          [xs, ys]
        end

        # The parts of two overlapping lines that only one of them covers.
        #
        # @param another [Line]
        # @return [Array(Line, Line), nil] nil when the lines do not overlap
        def xor(another)
          return nil unless overlaps?(another)

          xs, ys = sorted_coords(another)
          xs.flatten!.sort!
          ys.flatten!.sort!

          [Line.new(Point[xs[0], ys[0]], Point[xs[1], ys[1]]),
           Line.new(Point[xs[2], ys[2]], Point[xs[3], ys[3]])]
        end

        # Moves the line so that it starts at its position, keeping its
        # length and direction.
        #
        # @return [Line] self
        def relocate!
          dx = p2.x - p1.x
          dy = p2.y - p1.y

          self.p1 = position.clone
          self.p2 = Point[p1.x + dx, p1.y + dy]
          self
        end

        # @return [Point] the middle of the line
        def center
          Point.new((p2.x + p1.x) / 2, (p2.y + p1.y) / 2)
        end

        # @return [Float]
        def length
          Math.sqrt(((p2.x - p1.x)**2) + ((p2.y - p1.y)**2))
        end

        # @return [String] the class and both points, such as "line {0,0}=>{1,0}"
        def to_s
          "#{self.class.name.gsub(/.*::/, '').downcase} #{p1}=>#{p2}"
        end

        # @param other [Line]
        # @return [Boolean] whether the lines join the same two points, either way round
        def eql?(other)
          (other.p1.eql?(p1) && other.p2.eql?(p2)) ||
            (other.p2.eql?(p1) && other.p1.eql?(p2))
        end

        # @return [Line] the same line, running from the lesser point to the greater
        def normalized
          p1 < p2 ? Line.new(p1, p2) : Line.new(p2, p1)
        end

        # Orders lines by their normalized points.
        #
        # @param other [Line]
        # @return [Integer, nil]
        def <=>(other)
          n1 = normalized
          n2 = other.normalized
          n1.p1.eql?(n2.p1) ? n1.p2 <=> n2.p2 : n1.p1 <=> n2.p1
        end

        # @param other [Line]
        # @return [Boolean] whether this line comes first, by p1 and then by p2
        def <(other)
          p1 == other.p1 ? p2 < other.p2 : p1 < other.p1
        end

        # @param other [Line]
        # @return [Boolean] whether this line comes last, by p1 and then by p2
        def >(other)
          p1 == other.p1 ? p2 > other.p2 : p1 > other.p1
        end

        # @return [Integer] the same for a line and its reverse
        def hash
          [p1.to_a, p2.to_a].sort.hash
        end

        # @return [Line] a copy with copies of both points
        def clone
          self.class.new(p1, p2)
        end
      end
    end
  end
end
