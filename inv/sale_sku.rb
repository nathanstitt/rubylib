require 'db'
require 'inv/sku'
require 'inv/sale_sku_return'


module INV

class SaleSKU
    DB_TABLE = 'sale_skus'

    attr_accessor :code, :descrip, :um,  :qty, :db_pk
    attr_writer  :discount, :price

    def SaleSKU.fields
	'id, sale_id, code, descrip, um, price, qty, discount, returned'
    end

    def initialize( sale, val=nil )
	@sale = sale
	if val
	    if val.is_a? Array
		@db_pk   = val[ 0 ].to_i
		#	    @sale_id = val[ 1 ].to_i
		@code    = val[ 2 ]
		@descrip = val[ 3 ]
		@um      = val[ 4 ]
		@price   = val[ 5 ].to_f
		@qty     = val[ 6 ].to_i
		@discount= val[ 7 ].to_i
		@returned= DB::Conv.to_b( val[ 8 ] )
	    else
		@code     = val.code
		@descrip  = val.descrip
		@um       = val.um
		@price    = val.undiscounted_price
		@qty      = val.qty
#		@db_pk    = val.db_pk
		@returned = val.returned?
		@discount = val.discount
	    end
	else
	    @returned = false
	    @discount=0
	end
    end
    
    def returned?
	@returned
    end

    def return_record
	SaleSKUReturn.find( self )
    end

    def return( reason )
	@returned = true
	DB.instance.begin_transaction
	if @db_pk
	    DB.instance.exec( 'update sale_skus set returned=\'t\' where id = ' + db_pk.to_s )
	else
	    raise 'Sale not finalized yet, unable to return item!'
	end
	ret = SaleSKUReturn.new( Hash[ 'sale_sku_id'=>db_pk, 'reason'=> reason ] )
	DB.instance.commit_transaction
	ret
    end

    def record( sale )
	if ! @db_pk
	    @db_pk = DB.instance.insert( 'insert into sale_skus (' + SaleSKU.fields + ') values ( nextval(\'sale_skus_seq\'),' +
					sale.db_pk.to_s + ',' +
					DB.quote( @code ) + ',' +
					DB.quote( @descrip ) + ',' +
					DB.quote( @um ) + ',' +
					@price.to_s + ',' +
					@qty.to_s + ',' +
					@discount.to_s + ',' +
					'\'f\')',
					'sale_skus_seq'
					)
	else
	    raise 'Sale Sku already saved! Cowardly Refusing to record again!'
	end
    end

    def sku
	INV::SKU.new( @sku_id )
    end

    def sale
	@sale
    end

    def price
	( @price * ( ( 100 - @discount ).to_f / 100 ) )
    end

    def discount
	@discount
    end

    def formated_price
	sprintf( "%0.2f",price)
    end

    def total
	price * qty
    end

    def formated_total
	sprintf( "%0.2f",total)
    end

    def undiscounted_price
	@price
    end

    def formated_undiscounted_price
	sprintf( '%0.2f', undiscounted_price )
    end

    def undiscounted_total
	undiscounted_price * qty
    end

    def formated_undiscounted_total
	sprintf( '%0.2f', undiscounted_total )
    end


    def formated_discount
	sprintf( '%0.0f%%', discount )
    end

end

end
