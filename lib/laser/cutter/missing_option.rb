# frozen_string_literal: true

module Laser
  module Cutter
    # Raised when a required option, such as a dimension or the thickness,
    # is missing.
    class MissingOption < Error; end
  end
end
