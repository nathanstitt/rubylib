require 'nas/db'
require 'nas/log'
require 'nas/util'
require 'nas/inv/so_sku'
require 'nas/dbtables/dbtables'
require 'nas/address'
module NAS

module INV

class SalesOrder < DBTables::SalesOrder

    attr_reader :printed_by, :picked_by, :shipped_by, :printed_on, :picked_on, :shipped_on

    def destroy
	Log.add( 'SalesOrder.destroy', caller.join("\n") )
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

    def SalesOrder.find( sono )
	orders=SalesOrder.matching( Hash[ 'number'=>sono ] )
	if orders.empty?
	    return nil
	else
	    return orders.first
	end
    end

    def SalesOrder.get( sono, socn )
	h=Hash[ 'number'=>sono.gsub(/\D/,''), 'custno'=>socn ]
	orders=SalesOrder.matching( h )
	if orders.empty?
 	    return SalesOrder.new( h )
	else
	    return orders.first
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

    def add_package( pskus )
	@packages.push( pskus )
	if @insurance
	    DBTables::PackageInsurance.new( Hash[ 'number' => @insurance.to_f, 'sales_order_id' => pk, 'package_number' => @packages.size ] )
	    @insurance=nil
	end
	pskus.each{ | sku |
 	    DBTables::SoSkuShipment.new( Hash[ 'sales_order_id' => pk, 'so_sku_id' => sku.pk, 'pkg_number' => @packages.size, 'shipped' => sku.qty_shipped ] )
	}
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
	res = DB.instance.exec( "select id,print_id from ups_packages where occured > now()-interval '1 day' and sales_order_id is null" )
	res.each do | tuple |
 	    if tuple[1] && tuple[1].count(';') == 1
		(so_id,package_num) = tuple[1].split(';')
		begin
		    DB.instance.exec( "update ups_packages set sales_order_id=#{so_id}, package_number=#{package_num} where id=#{tuple[0]}" )
		rescue DB::EXCEPTION
		end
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

    def set_picked
	self.printed=0
    end

    def SalesOrder.unpicked
	res=DB.instance.exec( "select #{fields} from sales_order where picked is null and printed is not null and canceled is null" )
	res.each do | tuple |
	    yield SalesOrder.new( NAS::Util.DB2Hash( res, tuple ) ) 
	end
    end

    def bill_addr
	@bill_addr = Address.new( bill_addr_id ) if ! @bill_addr
	@bill_addr
    end

    def ship_addr
	@ship_addr = Address.new( ship_addr_id ) if ! @ship_addr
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

    def set_skus( skus_qty )
	DB.instance.exec( "delete from so_sku_xref where sales_order_id = #{pk}" )
	if @skus
	    @skus.clear
	else
	    @skus = Array.new
	end
	skus_qty.each{ | sku, qty |
	    @skus.push( sku )
	    DB.instance.exec( "insert into so_sku_xref( sales_order_id,sales_sku_id, req_qty ) values ( #{pk},#{sku.pk},#{sku.req})" )
	}
    end

    def get_sku( code )
	for sku in skus
	    return sku if sku.code == code
	end
	nil
    end
    
    def add_insurance( number )
	@insurance=number
    end

    def skus
	return @skus if @skus
	@skus = Array.new
	sql = "select #{SOSKU.fields},so_sku_xref.req_qty from #{SOSKU.table},so_sku_xref where so_sku_xref.sales_sku_id=so_sku.id and so_sku_xref.sales_order_id=#{pk} order by bin, so_sku_xref.id"
	res=DB.instance.exec( sql )
	res.each do | tuple |
	    sku = SOSKU.new( Util.DB2Hash( res, tuple ) )
	    sku.req=tuple.last.to_s
	    sku.so_number = number
	    @skus.push( sku )
	end
	@skus
    end

end

end # module inv

end # module NAS
