class DB

class Comma

    def initialize
	@count = 0
    end

    def +( p )
	return self.to_s+p.to_s
    end

    def to_s
	ret = String.new("")
	if @count != 0
	    ret = ","
	end
	@count+=1
	ret
    end

    def reset
	@count=0
    end
end

end
