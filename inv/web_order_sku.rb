require 'nas/address'
require 'nas/dbtables/dbtables'

module NAS
module INV

class WebOrderSku <  DBTables::WebOrderSku

    def initialize( var )
	super( var )
    end

    def total_price
	price*qty
    end

end


end
end
