require 'nas/address'
require 'nas/dbtables/dbtables'
require 'nas/inv/shipping_charges.rb'
require 'nas/inv/web_order_sku'

module NAS
module INV

class WebOrder <  DBTables::WebOrder



    def initialize( var )
	super( var )
	@skus=Array.new
	if ! var.is_a? Hash
	    res=DB.instance.exec( "select #{WebOrderSku.fields} from #{WebOrderSku.table} where web_order_id=#{pk.to_i}" )
	    res.each do | tuple |
		@skus.push( WebOrderSku.new( Util.DB2Hash( res, tuple ) ) )
	    end
	end
    end

    def billing_address
	@bill_addr=Address.new( bill_addr_id ) if ! @bill_addr
	@bill_addr
    end

    def shipping_address
	if ship_addr_id
	    @ship_addr=Address.new( ship_addr_id ) if ! @ship_addr
	    return @ship_addr
	else
	    return Address::BLANK
	end
    end

    def WebOrder.place( user, cart, name, email, phone, bill_address, ship_address=nil )
	sc=ShippingCharges.new( user, cart.subtotal(user) )
	data=Hash[
	    'user_id'=>user.db_pk,
	    'bill_addr_id'=>bill_address.pk,
	    'received_on'=>Time.now,
	    'tax_charged'=>sc.tax,
	    'shipping_charged'=>sc.shipping,
	    'handling_charged'=>sc.handling,
	    'contact'=>name,
	    'email'=>email,
	    'phone'=>phone 
	]
	if ship_address
	    data['ship_addr_id']=ship_address.pk
	end
	order = WebOrder.new( data  )
	cart.each{ | s | 
	    h=Hash[ 'web_order_id'=>order.pk,'qty'=>s.qty,'code'=>s.sku.code,'descrip'=>s.sku.descrip,'um'=>s.sku.um,'price'=> user.price_sku(s.sku) ]
	    sk=WebOrderSku.new(h)
	    order.add_sku( sk )
	}
	return order
    end

    def user
	@user = User.load( user_id ) if ! @user
	@user
    end

    def add_sku( sku )
	@skus.push( sku )
    end

    def subtotal
	subtotal=Money.new
	@skus.each{ | s | subtotal+=s.total_price }
	subtotal
    end

    def each_sku
	@skus.each{ | s | yield s }
    end

end


end
end
