
require 'nas/dbtables/dbtables'

module NAS
module INV

class WebOrderCharge <  DBTables::WebOrderCharges


    def WebOrderCharge.for_order( order )
	return  WebOrderCharge.matching( Hash['web_order_id'=>order.db_pk ] )
    end

end


end
end
