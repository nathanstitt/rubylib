require 'nas/db/update'

module NAS
class DB
module Update


    class SalesTax < UpdateBase

	RENAME_COLS = Hash.new
	FILES = [ 
	    [  'ardata1/arcash01.dbf', 'arcash' ],
	    [  'ardata1/armast01.dbf', 'armast' ]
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




    end # class Customers
    


end # module Update
end # class DB
end # module NAS
