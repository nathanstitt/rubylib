
require 'db/row'
require 'payment/type'

class Payment


    DB_TABLE = 'payments'
    DB_SEQ = 'payments_seq'
    DB_FIELDS = Array['id', 'sale_id', 'method_id','customer_id','amtreceived','transaction_id' ]
    include DB::Row
 
    def initialize( vars )
	initialize_vars( vars )
    end

    def payment_method
	return Payment::Type.find( method_id )
    end

    def name_of
	Payment::Type.find( method_id ).name
    end

    def change_given
	amtreceived - total
    end

    def sale
	INV::Sale.new( sale_id )
    end

    def Payment.belonging_to( sale )
	payments = Array.new
	res = DB.instance.exec( 'select ' + fields + ' from payments where sale_id = ' + sale.db_pk.to_s )
	res.each do | tuple |
	    payments.push( Payment.new( Util.DB2Hash( res, tuple ) ) )
	end
	payments
    end


    def Payment.total( payments )
	total = 0.0
	for p in payments
	    total += p.amtreceived
	end
	total
    end


    def Payment.formated_total( payments )
	sprintf('%.2f',Payment.total( payments ))
    end


end
