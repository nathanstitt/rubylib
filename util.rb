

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
    

    def Util.CGI_Saver( obj, cgi )
	for method in obj.db_fields
	    if ( cgi.has_key? method ) && ! ( obj.send( method ).to_s == cgi[ method ][0] )
		obj.send( method + '=',  cgi[ method ] )
	    end
	end
    end

end
