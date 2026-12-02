# frozen_string_literal: true

module Laser
  module Cutter
    module Geometry
      # A fixed list of coordinates held as a Vector: the base of {Point} and
      # {Dimensions}. Two tuples are equal when their coordinates are within
      # {PRECISION} of each other.
      class Tuple
        # @!attribute [rw] coords
        #   @return [Vector] the coordinates, as Floats
        attr_accessor :coords

        # The squared distance below which two coordinates count as equal.
        PRECISION = 0.000001

        # @param args [Array] the coordinates, as numbers, or one String
        #   ("1,2"), Hash ({x: 1, y: 2}), Array, Tuple or Vector
        def initialize(*args)
          x = args.first
          coordinates = case x
                        when String
                          parse_string(x)
                        when Hash
                          parse_hash(x)
                        when Array
                          x.clone
                        when Tuple, Vector
                          x.to_a
                        else
                          args.clone
                        end
          coordinates.map!(&:to_f)
          self.coords = Vector.[](*coordinates)
        end

        # Shifts the tuple.
        #
        # @param x [Vector, Tuple, Numeric] the shift, or its x
        # @param y [Numeric, nil] the y of the shift, when x is a number
        # @return [Tuple] a new tuple of the same class
        def +(x, y = nil)
          shift = if x.is_a?(Vector)
                    x
                  elsif x.is_a?(Tuple)
                    x.coords
                  elsif y
                    Vector.[](x, y)
                  end
          self.class.new(coords + shift)
        end

        # The same as {#+}.
        #
        # @return [Tuple]
        alias_method :plus, :+

        # @return [Array<Float>] the coordinates
        def to_a
          coords.to_a
        end

        # @return [String] the coordinates to five digits, as "{1.00000,2.00000}"
        def to_s
          "{#{coords.to_a.map { |a| sprintf('%.5f', a) }.join(separator)}}"
        end

        # @return [true]
        # @raise [RuntimeError] when a coordinate is nil
        def valid?
          raise "Have nil value: #{inspect}" if coords.to_a.any?(&:nil?)

          true
        end

        # @param value [Float] the new x
        # @return [Float] the value
        def x=(value)
          self.coords = Vector.[](value, coords.[](1))
        end

        # @param value [Float] the new y
        # @return [Float] the value
        def y=(value)
          self.coords = Vector.[](coords.[](0), value)
        end

        # @return [Float] the first coordinate
        def x
          coords.[](0)
        end

        # @return [Float] the second coordinate
        def y
          coords.[](1)
        end

        # @return [String] the separator between the coordinates in a String
        def separator
          ','
        end

        # @param value [Integer] the index of a coordinate
        # @return [Float, nil] the coordinate
        def [](value)
          coords.[](value)
        end

        # The keys a Hash of coordinates uses, in order. A subclass with other
        # coordinates overrides it, and {#separator} with it.
        #
        # @return [Array<Symbol>]
        def hash_keys
          [:x, :y]
        end

        # @param other [Tuple, Object]
        # @return [Boolean] whether every coordinate is within {PRECISION} of the other's
        def eql?(other)
          return false unless other.respond_to?(:coords)

          equal = true
          coords.each_with_index do |c, i|
            if (c - other.coords.to_a[i])**2 > PRECISION
              equal = false
              break
            end
          end
          equal
        end

        # Orders by x, then by y.
        #
        # @param other [Tuple]
        # @return [Integer, nil]
        def <=>(other)
          x == other.x ? y <=> other.y : x <=> other.x
        end

        # @param other [Tuple]
        # @return [Boolean] whether this tuple comes first, by x and then by y
        def <(other)
          x == other.x ? y < other.y : x < other.x
        end

        # @param other [Tuple]
        # @return [Boolean] whether this tuple comes last, by x and then by y
        def >(other)
          x == other.x ? y > other.y : x > other.x
        end

        # @return [Tuple] a copy that does not share its coordinates
        def clone
          clone = super
          clone.coords = coords.clone
          clone
        end

        private

        # @param string [String] the coordinates, such as "100,50"
        # @return [Array<Float>] such as [100.0, 50.0]
        def parse_string(string)
          string.split(separator).map(&:to_f)
        end

        # @param hash [Hash] the coordinates by {#hash_keys}
        # @return [Array] the coordinates in order
        def parse_hash(hash)
          hash_keys.map{ |k, _v| hash[k] }
        end
      end
    end
  end
end
