# frozen_string_literal: true

module Laser
  module Cutter
    # The settings of one box, as the renderers take them: a Hash with
    # Symbol keys, read as methods (config.width). It expands the
    # --box WxHxD/T[/N] shorthand, casts numeric Strings to Floats, and fills
    # in the kerf, margin, padding and stroke for the units, and a notch of
    # three times the thickness.
    class Configuration < Hashie::Mash
      include ::Hashie::Extensions::Mash::SymbolizeKeys

      # The --box shorthand: WxHxD/T, or WxHxD/T/N with a notch.
      SIZE_REGEXP = %r{[\d.]+x[\d.]+x[\d.]+/[\d.]+(/[\d.]+)?}

      # Distances, in the units of the box: cast to floats, and converted with the units.
      FLOATS   = %i(width height depth front_height thickness notch margin padding stroke kerf).freeze
      # Angles, in degrees: cast to floats, and left alone when the units change.
      ANGLES   = %i(slope).freeze
      # Settings that must not be zero.
      NON_ZERO = %i(width height depth thickness stroke).freeze
      # Settings that must be given.
      REQUIRED = %i(width height depth thickness notch file).freeze

      @mutex = Mutex.new

      class << self
        # @!attribute [rw] mutex
        #   @return [Mutex] guards the computing of {.defaults}
        # @!attribute [rw] defaults
        #   @return [Hashie::Mash] the defaults, with the distances for :in and :mm
        attr_accessor :mutex, :defaults

        # Computes the defaults once.
        #
        # @return [Hashie::Mash] a copy of the defaults
        def compute_defaults!
          mutex.synchronize do
            if defined?(@defaults)
              @defaults
            else
              @defaults = compute_metric_units!
            end
          end.dup
        end

        # @return [Hashie::Mash] the defaults, with the distances for inches
        #   and the same converted to millimetres
        def compute_metric_units!
          defaults = Hashie::Mash.new({
                                        units:       :in,
                                        page_layout: 'portrait',
                                        lid:         'full',
                                        metadata:    true,
                                        in:          {
                                          kerf:    0.0024, # smallest kerf for thin material, usually it's more than that.
                                          margin:  0.125,
                                          padding: 0.1,
                                          stroke:  0.001,
                                        }
                                      })

          defaults[:mm] = defaults[:in].map { |k, v| [k, UnitsConverter.in2mm(v)] }.to_h
          defaults
        end
      end

      compute_defaults!

      # @param options [Hash] the settings, by String or Symbol key; nil
      #   values, a blank lid and units it does not know are dropped
      def initialize(options = {})
        ::Hashie::Extensions::SymbolizeKeys.symbolize_keys!(options)

        options.delete_if { |_k, v| v.nil? }
        options.delete(:lid) if options[:lid].to_s.empty? # a blank form field
        if options[:units]
          unit = options[:units].to_sym
          unless self.class.defaults.key?(unit) || self.class.defaults.key?(unit.to_s)
            options.delete(:units)
          end
        end

        super(self.class.defaults.merge(options))

        if box =~ SIZE_REGEXP
          dim, self[:thickness], self[:notch]       = self[:box].split('/')
          self[:width], self[:height], self[:depth] = dim.split('x')
          delete(:box)
        end
        (FLOATS + ANGLES).each do |k|
          self[k] = self[k].to_f if self[k].is_a?(String)
        end
        merge!(self.class.defaults[self[:units].to_sym].merge(self))
        self[:notch] = (self[:thickness] * 3.0).round(5) if self[:thickness] && self[:notch].nil?
      end

      # Checks that the settings make a box.
      #
      # @return [void]
      # @raise [MissingOption] when a required setting is missing
      # @raise [ZeroValueNotAllowed] when a setting that must not be zero is
      # @raise [InvalidOption] for a lid it does not know, or a slope that does not make a box
      def validate!
        missing = []
        REQUIRED.each { |k| missing << k if self[k].nil? }
        raise MissingOption, "#{missing.join(', ')} #{missing.size > 1 ? 'are' : 'is'} required, but missing." unless missing.empty?

        zeros = []
        NON_ZERO.each { |k| zeros << k if self[k] == 0 }
        raise ZeroValueNotAllowed, "#{zeros.join(', ')} #{zeros.size > 1 ? 'are' : 'is'} required, but is zero." unless zeros.empty?

        unless Box::LIDS.include?(lid.to_s.to_sym)
          raise InvalidOption, "lid is #{lid.to_s.inspect}, but must be one of: #{Box::LIDS.join(', ')}."
        end

        Sloped::Request.validate!(self)
      end

      # Converts every distance to other units, and leaves angles alone.
      #
      # @param new_units [String, Symbol] "in" or "mm"
      # @return [Symbol, nil] the new units, or nil when nothing changed
      def change_units(new_units)
        new_units = new_units.to_sym
        return if new_units == units.to_sym
        return unless self.class.defaults.key?(new_units)

        k = units.to_sym == :in ? UnitsConverter.in2mm(1.0) : UnitsConverter.mm2in(1.0)

        FLOATS.each do |field|
          next if send(field).nil?

          send("#{field}=", (send(field) * k).round(5))
        end

        self.units = new_units
      end
    end
  end
end
