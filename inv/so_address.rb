require 'nas/db'
require 'nas/db/row'

module NAS

module INV

class SOAddress
    DB_TABLE = 'so_address'
    DB_SEQ = 'so_address_seq'
    DB_FIELDS=Array['id','name','line1','line2','city','state','zip' ]
    include DB::Row

    def initialize( var )
	initialize_vars( var )
    end

#     def SOAddress.find_matching( h )
# 	sql = 'select ' + fields + ' from ' + DB_TABLE + ' where ' 
# 	comma = DB::Comma.new
# 	first = true
# 	h.each{ |k,v|
# 	    next if v.is_a?(String) && v.empty?
# 	    if first
# 		first=false
# 	    else
# 		sql+=' and '
# 	    end
# 	    sql << DB_TABLE << '.' << k.to_s << ' = ' << DB.quote( v )
# 	}
# 	puts sql
# 	res =  DB.instance.exec( sql )
# 	if res.num_tuples > 0
# 	    SOAddress.new( Util.DB2Hash( res, res[0] ) )
# 	else
# 	    nil
# 	end
#     end
end

end # module inv

end # module NAS
