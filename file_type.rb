require 'stringio'

require 'nas/db'
require 'nas/db/row'
require 'nas/image_size'
require 'nas/file'

module NAS

class WebFile

class Type
    DB_TABLE = 'file_type'
    DB_FIELDS=Array['id','name']
    DB_SEQ = 'file_type_seq'

    include DB::Row


    def initialize( var )
	initialize_vars( var )
    end


    def Type.find( name )
	res = DB.instance.exec( 'select ' << fields << ' from file_type where name = ' + DB.quote( name ) )
	if res.num_tuples > 0
	    Type.new( Util.DB2Hash( res, res[0] ) )
	else
	    nil
	end
    end

    def Type.all
	if ! @all
	    @all = Array.new
	    res = DB.instance.exec( 'select id,name from file_type order by name' )
	    res.each do | tuple |
		@all.push( Type.new( Util.DB2Hash( res, tuple ) ) )
	    end
	end
	@all
    end
end

end # file

end # module NAS
