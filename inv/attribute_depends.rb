
module INV

class IllegalAttribute
    attr_accessor :selected, :illegal
    def initialize( sel,ill )
	@selected = sel
	@illegal = ill
    end

end

end
