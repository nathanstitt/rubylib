require 'nas/dbtables/dbtables'

module NAS

module INV

class SOSKU < DBTables::SoSku

    attr_accessor :shipped_on, :req, :so_number

    def initialize( var )
	super( var )
    end

    def qty_shipped=(qty)
	@qty_shipped=qty
    end

    def qty_shipped
	return @qty_shipped if @qty_shipped
	sql="select sum(shipped) from so_sku_shipment where so_sku_id = #{db_pk} and sales_order_id in (select sales_order.id from sales_order where number='#{so_number}')"
	return @qty_shipped = DB.instance.singleval(sql)
    end

    def shipped_complete?
	qty_shipped.to_i == req.to_i
    end

    def original
    	SKU.find_one( code )
    end

    def shipped?
	nil == shipped_on
    end

    def back_ordered
	self.req.to_i - self.qty_shipped
    end

end

end # module inv

end # module NAS
