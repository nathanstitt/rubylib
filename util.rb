

class Util


    def Util.DB2Hash( res, tup )
	h = Hash.new
	i = 0
	tup.each do | field |
	    h[ res.fieldname( i ) ] = field.send( DB.type( res.type( i ) ) )
	    i += 1
	end
	h
    end
    


end
