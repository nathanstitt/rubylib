
require 'inv/sale_sku'
require 'payment'
require 'customer'
module INV

class Sale

    DB_TABLE = 'sales'
    DB_SEQ = 'sales_seq'
    DB_FIELDS = Array['id', 'customer_id',  'subtotal','TIMEoccured']
    include DB::Row

    def Sale.find_on_date( date )
	sales = Array.new
	res = DB.instance.exec( 'select ' + fields + ' from ' + DB_TABLE + ' where ' + DB.date_trunc('day','occured') + ' = \'' + date.strftime('%Y-%m-%d') + '\'' )
	res.each do | tuple |
	    sales.push( INV::Sale.new( Util.DB2Hash( res, tuple ) ) )
	end
	sales
    end

    def initialize( var )
	initialize_vars( var )
    end

    def amount_returned
	total = 0.0
	for sku in skus
	    if sku.returned?
		total += sku.total
	    end
	end
	total
    end

    def formated_subtotal
	sprintf( "%0.2f",subtotal )
    end

    def tax
	tot = 0.0
	for s in skus
	    tot = sprintf('%.2f', tot).to_f + s.formated_tax.to_f
	end
	tot
    end

    def formated_tax
	sprintf( "%0.2f",tax )
    end

    def total
	 formated_tax.to_f + formated_subtotal.to_f
    end

    def formated_total
	sprintf( "%0.2f",total )
    end

    def payments
	Payment.belonging_to( self )
    end


    def change_given
	rec = Payment.formated_total( payments ) 
	tot = formated_total
	rec.to_f - tot.to_f
    end

    def formated_change_given
	sprintf( '%.2f', change_given )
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



end

end
