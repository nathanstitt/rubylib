module NAS

module PDF
  class Color
    def initialize(r = 0, g = 0, b = 0)
      @r = r
      @g = g
      @b = b
    end

    attr_accessor :r, :g, :b
  end
end

end # module NAS
