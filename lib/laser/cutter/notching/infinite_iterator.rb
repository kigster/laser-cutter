# frozen_string_literal: true

module Laser
  module Cutter
    module Notching
      # Hands out copies of the items of an array in turn, starting again at
      # the first after the last, for ever.
      InfiniteIterator = Struct.new(:array) do
        # @!attribute [rw] next_index
        #   @return [Integer] the index of the item {#next} returns
        # @!attribute [rw] calls
        #   @return [Integer] how many times {#next} has been called
        attr_accessor :array, :next_index, :calls

        # @param array [Array] the items, each answering clone
        def initialize(array)
          self.array = array
          self.calls = 0
          self.next_index = 0
        end

        # @yieldparam item [Object] a copy of the next item
        # @yieldparam calls [Integer] how many times next has been called, this time included
        # @yieldreturn [Object] what next returns instead
        # @return [Object] a copy of the next item, or what the block returned
        def next
          item = array[next_index].clone
          self.next_index += 1
          self.next_index %= array.size
          self.calls += 1
          item = yield item, calls if block_given?
          item
        end
      end
    end
  end
end
