require 'nas/inv/sale_sku'
require 'nas/payment'
require 'nas/customer'

module NAS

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

    def Sale.find_between_dates( start,finish )
	sales = Array.new
	res = DB.instance.exec( "select #{fields} from #{DB_TABLE} where occured >= '#{start.strftime('%Y-%m-%d')}' and occured <= '#{finish.strftime('%Y-%m-%d')}'" )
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


    def tax
	tot = Money.new
	for s in skus
	    tot += s.tax
	end
	tot
    end

    def total
	 tax + subtotal
    end


    def payments
	Payment.belonging_to( self )
    end


    def change_given
	Payment.total( payments ) - total
    end


    def skus
	if ! @skus
	    @skus = Array.new
	    res = DB.instance.exec( 'select ' + SaleSKU.fields + ' from ' + SaleSKU::DB_TABLE + ' where sale_id = ' + db_pk.to_s + ' order by id' );
	    res.each do | tuple |
		@skus.push( INV::SaleSKU.new( self,  tuple ) )
	    end
	end
	@skus
    end

    def customer
	@customer = Customer.new( customer_id ) if ! @customer
	@customer
    end

end

end # module INV

end # module NAS
