require 'nas/db/row'
require 'nas/inv/item'
require 'nas/inv/attribute'

module NAS
class DB

class TableUpdate


    DB_TABLE = 'table_update'
    DB_SEQ = 'table_update_seq'
    DB_FIELDS=Array['id','TIMEdate_entered', 'completed', 'commands' ]
    include DB::Row

    def initialize( var )
	initialize_vars( var )
    end

    def execute
	DB.instance.exec( commands )
	self.completed = true
    end

    def TableUpdate.uncompleted
 	res = DB.instance.exec( 'select ' << fields << ' from ' << DB_TABLE << ' where completed=\'f\'' )
	res.each do| tuple |
	    yield TableUpdate.new( Util.DB2Hash( res, tuple ) )
	end
    end

end # class TableUpdate

end # class DB

end # module NAS
