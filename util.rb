module NAS

class Util

    def Util.DB2Hash( res, tup, h = Hash.new )
	i = 0
	tup.each do | field |
	    if ! field
		h[ res.fieldname( i ) ] = nil
	    else
		h[ res.fieldname( i ) ] = DB.convert( res.type( i ), field, res.fieldname( i ) )
	    end
	    i += 1
	end
	h
    end
    
    def Util.CGI_Hash_Creator( type, cgi )
	ret=Hash.new
	for method in type::DB_FIELDS
	    if ( cgi.has_key? method ) && ( ! cgi[ method ].first.empty? )
		ret[ method ] = cgi[ method ].first
	    end
	end
        ret
    end

    def Util.CGI_Saver( obj, cgi )
	for method in obj.type::DB_FIELDS
	    if cgi.has_key? method
		val = cgi[ method ].first
		val = cgi[ method ].first.read if val.is_a? StringIO
		obj.send( method + '=',  val ) if obj.send( method ).to_s != val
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


    def Util.price( sku,user )
	return sprintf( "%.2f", sku.price1.to_f )
    end
end


end # module NAS
