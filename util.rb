

class Util

    def Util.DB2Hash( res, tup, h = Hash.new )
	i = 0
	tup.each do | field |
	    if ! field
		h[ res.fieldname( i ) ] = nil
	    else
		h[ res.fieldname( i ) ] = field.send( DB.type( res.type( i ) ) )
	    end
	    i += 1
	end
	h
    end
    

    def Util.CGI_Saver( obj, cgi )
	for method in obj.type::DB_FIELDS
	    if ( cgi.has_key? method ) && ! ( obj.send( method ).to_s == cgi[ method ][0] )
		obj.send( method + '=',  cgi[ method ] )
	    end
	end
    end

    def Util.fields( flds )
	s=String.new
	first = true
	for field in flds
	    if first
		first = false
	    else
		s << ','
	    end
	    s << field
	end
	s
    end


    def Util.price( sku )
	return sprintf( "%.2f", sku.price1.to_f )
    end
end
