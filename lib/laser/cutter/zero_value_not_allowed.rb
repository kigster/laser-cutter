# frozen_string_literal: true

module Laser
  module Cutter
    # Raised when an option that must be above zero, such as a dimension or
    # the thickness, is zero.
    class ZeroValueNotAllowed < MissingOption; end
  end
end
