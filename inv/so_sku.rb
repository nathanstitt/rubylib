require 'nas/db'
require 'nas/db/row'

module NAS

module INV

class SOSKU
    DB_TABLE = 'so_sku'
    DB_SEQ = 'so_sku_seq'
    DB_FIELDS=Array['id','bin', 'req', 'num', 'descrip', 'unit_price', 'ext_price' ]
    include DB::Row

    attr_accessor :shipped_on, :qty_shipped


    def initialize( var )
	initialize_vars( var )
    end

    def shipped_complete?
	qty_shipped.to_i == req.to_i
    end

    def shipped?
	nil == shipped_on
    end


end

end # module inv

end # module NAS
