
require 'inv/sale_sku'
require 'payment'
module INV

class Sale

    DB_TABLE = 'sales'
    DB_SEQ = 'sales_seq'
    DB_FIELDS = Array['id', 'customer_id', 'payment_id', 'subtotal','tax','occured']
    include DB::Row


    def initialize( var )
	initialize_vars( var )
    end


    def formated_subtotal
	sprintf( "%0.2f",tax)
    end

    def formated_tax
	sprintf( "%0.2f",tax )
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
	    res = DB.instance.exec( 'select ' << SaleSKU.fields << ' from ' << SaleSKU::DB_TABLE << ' where sale_id = ' << db_pk.to_s );
	    res.each do | tuple |
		@skus.push( INV::SaleSKU.new(  tuple ) )
	    end
	end
	@skus
    end

    
    def clear
	@skus.clear
    end

end

end
