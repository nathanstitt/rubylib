require 'nas/db'
require 'nas/inv/so_sku'
require 'nas/dbtables/dbtables'
require 'nas/inv/so_address'
module NAS

module INV

class SalesOrder < DBTables::SalesOrder
 

    attr_reader :printed_by, :picked_by, :shipped_by, :printed_on, :picked_on, :shipped_on

    def destroy
    	DB.instance.exec( 'delete from sales_order where id = ' + pk.to_s )
    end
    
    def initialize( var )
	@packages=Array.new
	super( var )
	if printed?
	    res=DB.instance.exec( 'select processor, ' + DB.epoch('occured') + ' from so_proc_step where id = ' + self.printed.to_s )
	    @printed_by = res[ 0,0 ]
	    @printed_on = Time.at( res[ 0,1 ].to_i )
	end
	if picked?
	    res=DB.instance.exec( 'select processor, ' + DB.epoch('occured') + ' from so_proc_step where id = ' + picked.to_s )
	    @picked_by = res[ 0,0 ]
	    @picked_on = Time.at( res[ 0,1 ].to_i )
	end
	if shipped?
	    res=DB.instance.exec( 'select processor, ' + DB.epoch('occured') + ' from so_proc_step where id = ' + shipped.to_s )
	    @shipped_by = res[ 0,0 ]
	    @shipped_on = Time.at( res[ 0,1 ].to_i )
	end
    end

    def each_package
	@packages.each{ |p| yeild p }
    end

    def has_packages?
	! @packages.empty?
    end

    def num_packages
	@packages.size
    end

    def last_package_skus
	return @packages[ @packages.size-1 ]
    end

    def add_package( skus )
	@packages.push( skus )
    end



    def printed?
    	nil != printed
    end
    
    def picked?
	nil != picked
    end

    def shipped?
	nil != shipped
    end

    def printed_by=( pb )
	@printed_on=Time.new
	@printed_by=pb
	self.printed=DB.instance.insert( 'insert into so_proc_step( processor, occured ) values ( ' + DB.quote( pb ) + ',\'' + @printed_on.to_s + '\')', 'so_proc_step_seq' )
    end

    def ship
	res = DB.instance.exec( "select tracking,print_id from ups_temp_tracking where print_id like '#{pk.to_s}:%'" )
	res.each do | tuple |
	    id = tuple[2].gsub(/\:.*/,'')
	    package_num = tuple[2].gsub(/.*\:/,'').to_i
	    sot = DBTables::SoTracking.new( Hash['sales_order_id'=>id,'weight'=>tuple[1],'tracking_number'=>tuple[0] ] )
	    
	    for sku in so.get_package_skus( package_num )
		DBTables::TrackingSkuXref.new( Hash['tracking_id'=>sot.pk, 'sales_sku_id'=>sku.pk ] )
	    end
	end
    end

    def picked_by=( pb )
	@picked_on=Time.new
	@picked_by=pb
	self.picked=DB.instance.insert( 'insert into so_proc_step( processor, occured ) values ( ' + DB.quote( pb ) + ',\'' + @picked_on.to_s + '\')', 'so_proc_step_seq' )
    end

    def shipped_by=( sb )
	@shipped_on=Time.new
	@shipped_by=sb
	self.shipped=DB.instance.insert( 'insert into so_proc_step( processor, occured ) values ( ' + DB.quote( sb ) + ',\'' + @shipped_on.to_s + '\')', 'so_proc_step_seq' )
    end

    
    def reprint?
	! other_copies.empty?
    end

    def other_copies
	if ! @other_copies
	    @other_copies = Array.new 
	    res=DB.instance.exec( 'select ' + fields_str + ' from sales_order where id != ' + pk.to_s + ' and number = ' + DB.quote( number ) + ' order by id desc' )
	    res.each do | tuple |
		order = SalesOrder.new( Util.DB2Hash( res, tuple ) ) 
		@other_copies.push( order )
	    end
	end
	@other_copies
    end

    def SalesOrder.unpicked
	res=DB.instance.exec( 'select ' + SalesOrder.fields + ' from sales_order where picked is null' )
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
	self.bill_addr_id=addr.pk
    end

    def ship_addr=(addr)
	@ship_addr=addr
	self.ship_addr_id=addr.pk
    end

    def add_sku( sku )
	DB.instance.exec( 'insert into so_sku_xref( sales_order_id,sales_sku_id) values (' + pk.to_s + ',' + sku.pk.to_s + ')' )
    end

    def get_sku( code )
	for sku in skus
	    return sku if sku.code == code
	end
	nil
    end

    def sku_packed_qty(code)
	qty=0
	@packages.each{ |p| p.each{ | sku | qty+=sku.qty_shipped if sku.code == code } }
	qty
    end

    def skus
	if ! @skus
	    @skus = Array.new
	    sql = "select #{SOSKU.fields} from #{SOSKU.table},so_sku_xref  where so_sku_xref.sales_sku_id=so_sku.id and so_sku_xref.sales_order_id=#{pk} order by bin"
	    res=DB.instance.exec( sql )
	    res.each do | tuple |
		sku = SOSKU.new( Util.DB2Hash( res, tuple ) )
		@skus.push( sku )
		sql="select  processor, #{DB.epoch('occured')} from so_proc_step where exists ( select 1 from so_sku_shipment where so_sku_shipment.shipped=so_proc_step.id and so_sku_shipment.so_sku_id=#{tuple.first})"
		ship_rec = DB.instance.exec(sql)
		if ship_rec.num_tuples > 0
		    sku.shipped_on = Time.at( ship_rec[0].to_i )
		    sku.qty_shipped = ship_rec[1]
		end
	    end
	end
	@skus.each{ | sku |
	    pending_qty = sku_packed_qty( sku.code )
	    sku.qty_shipped=pending_qty if pending_qty > 0
	}
	@skus
    end
end

end # module inv

end # module NAS
