require 'nas/db'
require 'nas/db/row'
require 'nas/inv/so_sku'
require 'nas/inv/so_address'
module NAS

module INV

class SalesOrder
    DB_TABLE = 'sales_order'
    DB_SEQ = 'sales_order_seq'
    DB_FIELDS=Array['id','number','custno','bill_addr_id','ship_addr_id','TIMEtaken_on','ship_method','payment_terms','ponum'\
	,'sales_territory','non_tax_subtotal','taxable_subtotal','tax_percentage','tax_amount','total','comments','printed','picked','shipped']
    include DB::Row

    attr_reader :printed_by, :picked_by, :shipped_by, :printed_on, :picked_on, :shipped_on

    def initialize( var )
	initialize_vars( var )

	res=DB.instance.exec( 'select processor, ' + DB.epoch('occured') + ' from so_proc_step where id = ' + @printed.to_s )
	@printed_by = res[ 0,0 ]
	@printed_on = Time.at( res[ 0,1 ].to_i )

	if picked?
	    res=DB.instance.exec( 'select processor, ' + DB.epoch('occured') + ' from so_proc_step where id = ' + @picked.to_s )
	    @picked_by = res.first[ 0 ]
	    @picked_on = Time.at( res.first[ 1 ] )
	end
	if shipped?
	    res=DB.instance.exec( 'select processor, ' + DB.epoch('occured') + ' from so_proc_step where id = ' + @shipped.to_s )
	    @shipped_by = res.first[ 0 ]
	    @shipped_on = Time.at( res.first[ 1 ] )
	end
    end

    def picked?
	nil != @picked
    end

    def shipped?
	nil != @shipped
    end

    def printed_by=( pb )
	@printed_on=Time.new
	@printed_by=pb
	@printed=DB.instance.insert( 'insert into so_proc_step( processor, occured ) values ( ' + DB.quote( pb ) + ',\'' + @printed_on.to_s + '\')', 'so_proc_step_seq' )
    end

    def picked_by=( pb )
	@picked_on=Time.new
	@picked_by=pb
	@picked=DB.instance.insert( 'insert into so_proc_step( processor, occured ) values ( ' + DB.quote( pb ) + ',\'' + @picked_on.to_s + '\')', 'so_proc_step_seq' )
    end

    def shipped_by=( sb )
	@shipped_on=Time.new
	@shipped_by=sb
	@shipped=DB.instance.insert( 'insert into so_proc_step( processor, occured ) values ( ' + DB.quote( pb ) + ',\'' + @shipped_on.to_s + '\')', 'so_proc_step_seq' )
    end

    
    def reprint?
	! other_copies.empty?
    end

    def other_copies
	if ! @other_copies
	    @other_copies = Array.new 
	    res=DB.instance.exec( 'select ' + fields + ' from sales_order where id != ' + db_pk.to_s + ' and number = ' + DB.quote( number ) + ' order by id desc' )
	    res.each do | tuple |
		order = SalesOrder.new( Util.DB2Hash( res, tuple ) ) 
		@other_copies.push( order )
	    end
	end
	@other_copies
    end

    def SalesOrder.unpicked
	res=DB.instance.exec( 'select ' + fields + ' from sales_order where picked is null' )
	res.each do | tuple |
	    yield SalesOrder.new( Util.DB2Hash( res, tuple ) ) 
	end
    end


    def bill_addr
	@bill_addr = SOAddress.new( bill_addr_id ) if ! @bill_addr
	@bill_addr
    end
    def ship_addr
	@ship_addr = SOAddress.new( ship_addr_id ) if ! @ship_addr
	@ship_addr
    end

    def bill_addr=( addr )
	@bill_addr=addr
	self.bill_addr_id=addr.db_pk
    end

    def ship_addr=(addr)
	@ship_addr=addr
	self.ship_addr_id=addr.db_pk
    end

    def add_sku( sku )
	if ! skus.include? sku 
	    @skus.push( sku )
	    DB.instance.exec( 'insert into so_sku_xref( sales_order_id,sales_sku_id) values (' + db_pk.to_s + ',' + sku.db_pk.to_s + ')' )
	end
    end

    def skus
	if ! @skus
	    @skus=Array.new
	    res=DB.instance.exec( 'select so_sku_xref.shipped,' + SOSKU.fields +
				 ' from so_sku, so_sku_xref where so_sku_xref.sales_sku_id=so_sku.id and so_sku_xref.sales_order_id = ' + db_pk.to_s + ' order by so_sku_xref.shipped, so_sku.bin')
	    res.each do | tuple |
		sku = SOSKU.new( Util.DB2Hash( res, tuple ) ) 
		@skus.push( sku )
		if tuple.first
		    ship_rec = DB.instance.exec( 'select ' + DB.epoch('occured') + ',qty_shipped from so_sku_skipment where id = ' + res.first )
		    sku.shipped_on = Time.at( ship_rec[0].to_i )
		    sku.qty_shipped = ship_rec[1]
		end
	    end
	end
	@skus
    end
end

end # module inv

end # module NAS
