
require 'inv/sale_sku'
require 'payment'
require 'customer'
module INV

class Sale

    DB_TABLE = 'sales'
    DB_SEQ = 'sales_seq'
    DB_FIELDS = Array['id', 'customer_id', 'payment_id', 'subtotal','tax','TIMEoccured']
    include DB::Row

    def Sale.find_on_date( date )
	orders = Array.new
	res = DB.instance.exec( 'select ' + fields + ' from ' + DB_TABLE + ' where ' + DB.date_trunc('day','occured') + ' = \'' + date.strftime('%Y-%m-%d') + '\'' )
	res.each do | tuple |
	    orders.push( INV::Sale.new( Util.DB2Hash( res, tuple ) ) )
	end
	orders
    end

    def initialize( var )
	initialize_vars( var )
    end


    def formated_subtotal
	sprintf( "%0.2f",subtotal )
    end

    def formated_tax
	sprintf( "%0.2f",tax )
    end
    
    def total
	tax+subtotal
    end

    def formated_total
	sprintf( "%0.2f",total )
    end

    def payment
	return ::Payment.new( payment_id )
    end

    def skus
	if ! @skus
	    @skus = Array.new
	    res = DB.instance.exec( 'select ' + SaleSKU.fields + ' from ' + SaleSKU::DB_TABLE + ' where sale_id = ' + db_pk.to_s );
	    res.each do | tuple |
		@skus.push( INV::SaleSKU.new( self,  tuple ) )
	    end
	end
	@skus
    end

    def customer
	@customer = ::Customer.new( customer_id ) if ! @customer
	@customer
    end
    
    def clear
	@skus.clear
    end

end

end
