require 'db'
require 'inv/sku'
require 'inv/sale_sku_return'


module INV

class SaleSKU
    DB_TABLE = 'sale_skus'

    attr_accessor :code, :descrip, :um,  :qty, :db_pk, :discount
    attr_writer   :price

    def SaleSKU.fields
	'id, sale_id, code, descrip, um, price, qty, discount, returned, tax'
    end

    def initialize( sale=nil, val=nil )
	@sale = sale
	@returned = false
	@discount=0
	if val.is_a? Array
	    array_set( val )
	elsif ( val.is_a?( SaleSKU ) || val.is_a?( SKU ) )
	    @code     = val.code
	    @sale_id  = val.sale_id if val.respond_to? :sale_id
	    @descrip  = val.descrip
	    @um       = val.um
	    @price    = val.undiscounted_price
	    @qty      = val.qty
	    @returned = val.returned?
	    @discount = val.discount.to_i
	elsif val
	    res = DB.instance.exec( 'select ' + SaleSKU.fields + ' from sale_skus where id = ' + val.to_s )
	    if res.status == PGresult::TUPLES_OK && res.num_tuples == 1
		array_set( res.result.first )
	    end
	end
    end

    def tax
	if @tax
	    @tax
	else
	    total * LocalConfig.tax_rate
	end
    end
    
    def formated_tax
	sprintf( '%.2f',tax )
    end

    def array_set( val )
	@db_pk   = val[ 0 ].to_i
	@sale_id = val[ 1 ].to_i
	@code    = val[ 2 ]
	@descrip = val[ 3 ]
	@um      = val[ 4 ]
	@price   = val[ 5 ].to_f
	@qty     = val[ 6 ].to_i
	@discount= val[ 7 ].to_i
	@returned= DB::Conv.to_b( val[ 8 ] )
	@tax     = val[9].to_f if val.size > 8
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
	@sale = sale
	if ! @db_pk
	    @db_pk = DB.instance.insert( 'insert into sale_skus (' + SaleSKU.fields + ') values ( nextval(\'sale_skus_seq\'),' +
					sale.db_pk.to_s + ',' +
					DB.quote( @code ) + ',' +
					DB.quote( @descrip ) + ',' +
					DB.quote( @um ) + ',' +
					@price.to_s + ',' +
					@qty.to_s + ',' +
					@discount.to_s + ',' +
					'\'f\',' +
					tax.to_s + ')',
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
	@sale = Sale.new( @sale_id ) if ! @sale 
	@sale
    end

    def price
	sprintf('%.2f', ( @price * ( ( 100 - @discount ).to_f / 100 ) ) ).to_f
    end

    def formated_price
	sprintf( "%0.2f",price)
    end

    def total
	price * qty
    end

    def total_with_tax
	total + tax
    end

    def formated_total_with_tax
	sprintf( '%.2f',total_with_tax)
    end

    def formated_total
	sprintf( '%0.2f',total)
    end

    def undiscounted_price
	@price
    end

    def formated_undiscounted_price
	sprintf( '%.2f', undiscounted_price )
    end

    def undiscounted_total
	undiscounted_price * qty
    end

    def formated_undiscounted_total
	sprintf( '%0.2f', undiscounted_total )
    end

    def formated_discount
	sprintf( '%i%%', discount )
    end

end

end
