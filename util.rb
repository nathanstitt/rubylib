

class Util


    def Util.DB2Hash( res, tup )
	h = Hash.new
	i = 0
	tup.each do | field |
	    if field == nil
		h[ res.fieldname( i ) ] = nil
	    else
		h[ res.fieldname( i ) ] = field.send( DB.type( res.type( i ) ) )
	    end
	    i += 1
	end
	h
    end
    


end
