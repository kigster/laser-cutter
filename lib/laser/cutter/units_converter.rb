# frozen_string_literal: true

module Laser
  module Cutter
    # Converts lengths between millimetres and inches, rounded to five digits.
    class UnitsConverter
      # @param value [Numeric] a length in millimetres
      # @return [Float] the same length in inches
      def self.mm2in(value)
        (0.039370079 * value).round(5)
      end

      # @param value [Numeric] a length in inches
      # @return [Float] the same length in millimetres
      def self.in2mm(value)
        (25.4 * value).round(5)
      end
    end
  end
end
