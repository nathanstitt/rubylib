
module NAS

class DB

class Comma

    def initialize
	@count = 0
    end

    def printed?
	@count != 0
    end

    def inc
	@count+=1
    end

    def +( p )
	ret = String.new
	if @count != 0
	    ret = ","
	end
	@count+=1
	ret + p.to_s
    end

    def to_s
	ret = String.new('')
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

end # class DB

end # module NAS
