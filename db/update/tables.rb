#!/usr/bin/ruby

require 'nas/db/update'

module NAS
class DB
module Update

class Tables < Master

    def files
	Array.new
    end
    
    def rename_dbf_columns
	Hash.new
    end
    
    def export
	yield 'table_update'
    end

    def sql
    end

end

end # module Update
end # class DB
end # module NAS

if __FILE__ == $0
    cu = NAS::DB::Update::Tables.new
    cu.do{ | success,msg | 
	puts msg
    }
end
