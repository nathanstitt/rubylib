
require 'db/row'
require 'payment/type'

class Payment


    DB_TABLE = 'payments'
    DB_SEQ = 'payments_seq'
    DB_FIELDS = Array['id', 'subtotal','received','tax','method_id','customer_id','amtreceived']
    include DB::Row
 
    def initialize( vars )
	initialize_vars( vars )
    end

    def payment_method
	return Payment::Type.find( method_id )
    end

    def total
	subtotal+tax
    end

    def change_given
	amtreceived - total
    end

end
