# frozen_string_literal: true

module Laser
  module Cutter
    # Lists the page sizes a PDF can take, in inches or millimetres.
    class PageManager
      # The page sizes Prawn knows, in PDF points, by name.
      SIZES = PDF::Core::PageGeometry::SIZES.clone.freeze

      # @return [String] "in" or "mm"
      attr_reader :units

      # @param units [String, Symbol] 'in' or 'mm'; the configuration's default is a Symbol
      def initialize(units)
        @units = units.to_s
      end

      # @return [String] one line for each page size, with its width and height
      def all_page_sizes
        output = +""
        page_size_values.each do |k|
          output << sprintf("\t%10s:\t%6.1f x %6.1f\n", *k)
        end
        output
      end

      # Converts a length into the units of this page manager.
      #
      # @param value [Numeric] the length
      # @param from_units [String, nil] "in" or "mm"; nil for PDF points,
      #   72 to the inch, which is what Prawn measures in
      # @return [Float]
      def value_from_units(value, from_units = nil)
        multiplier = if from_units.nil?
                       if units.eql?('in')
                         1.0 / 72.0 # PDF units per inch
                       else
                         25.4 * 1.0 / 72.0
                       end
                     elsif units.eql?(from_units)
                       1.0
                     elsif units.eql?('in') && from_units.eql?('mm')
                       (1.0 / 25.4)
                     else
                       25.4
                     end
        value.to_f * multiplier
      end

      # @return [Array<Array(String, Float, Float)>] each page size, sorted by
      #   name, with its width and height in {#units}
      def page_size_values
        h = Hashie::Mash.new(SIZES)
        h.keys.sort.map do |k|
          [k, value_from_units(h[k][0].to_f), value_from_units(h[k][1].to_f)]
        end
      end
    end
  end
end
