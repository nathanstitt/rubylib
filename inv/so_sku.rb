require 'nas/dbtables/dbtables'

module NAS

module INV

class SOSKU < DBTables::SoSku

    attr_accessor :shipped_on, :qty_shipped

    def initialize( var )
	super( var )
	self.qty_shipped=0
    end

    def shipped_complete?
	qty_shipped.to_i == req.to_i
    end

    def original
    	SKU.find_one( code )
    end

    def shipped?
	nil == shipped_on
    end

    def back_ordered
	self.req.to_i - self.qty_shipped
    end

end

end # module inv

end # module NAS
