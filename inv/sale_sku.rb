require 'nas/db'
require 'nas/inv/sku'
require 'nas/inv/sale_sku_return'

module NAS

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
	    @discount = val.discount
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
	    Money.new( total * LocalConfig.tax_rate )
	end
    end

    def each
	[ :code, :descrip, :um, :undiscounted_price, :discount, :price, :qty, :total ].each{ | m |
	    yield self.method( m ).call
	}
    end

    def array_set( val )
	@db_pk   = val[ 0 ].to_i
	@sale_id = val[ 1 ].to_i
	@code    = val[ 2 ]
	@descrip = val[ 3 ]
	@um      = val[ 4 ]
	@price   = Money.new( val[ 5 ] )
	@qty     = val[ 6 ].to_i
	@discount= val[ 7 ].to_i
	@returned= DB::Conv.to_b( val[ 8 ] )
	@tax     = Money.new( val[9] ) if val.size > 8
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
	@price.discount( @discount )
    end

    def total
	price * qty
    end

    def total_with_tax
	total + tax
    end


    def undiscounted_price
	@price
    end

    def formated_discount
	discount.to_s + '%'
    end

    def undiscounted_total
	undiscounted_price * qty
    end


end

end # module INV

end # module NAS

