#!/usr/bin/ruby

require 'nas/db/update'

module NAS
class DB
module Update


    class SalesTax < Master

	RENAME_COLS = Hash.new
	FILES = [ 
	    [  'zipsales/flat.dbf', 'zipsales' ],
	    [  'zipsales/plus4.dbf', 'zipsalesplus' ]
	]
	
	def rename_dbf_columns
	    RENAME_COLS
	end

	def initialize
	    super
	end

	def files
	    FILES
	end

	def sql
	    yield [ 'clear taxrates' , 'delete from tax_rates' ]

	end

    end # class SalesTax
    


end # module Update
end # class DB
end # module NAS



if __FILE__ == $0
    cu = NAS::DB::Update::SalesTax.new
    cu.do { | success,msg | 
	puts msg
    }
end
