require 'nas/address'
require 'nas/payment/credit_card'
require 'nas/dbtables/dbtables'
require 'nas/inv/web_order_sku'
require 'nas/inv/web_order_category'
require 'nas/payment/credit_card/background_authorize'

require 'nas/util'
require 'nas/rmail'
require 'net/smtp'

module NAS
module INV

class WebOrder <  DBTables::WebOrder
    attr_reader :skus
    def initialize( var )
	super( var )
	@skus=Array.new
	if ! var.is_a? Hash
	    res=DB.instance.exec( "select #{WebOrderSku.fields} from #{WebOrderSku.table} where web_order_id=#{pk.to_i}" )
	    res.each do | tuple |
		@skus.push( WebOrderSku.new( NAS::Util.DB2Hash( res, tuple ) ) )
	    end
	end
    end

    def cust_code
	user=self.user
	if user
	    return user.code
	else
	    return NAS::User::ANON_USER.real_acct.code
	end
    end

    def filed?
	category_id != WebOrderCategory::NEW_ORDER_CATEGORY_ID
    end

    def file_into( category )
	self.category_id = category.db_pk
    end

    def payment_type
	if on_credit_card?
	    return 'Credit Card'
	else
	    return payment_method
	end
    end

    def on_credit_card?
	! self.latest_authorization.nil?
    end

    def send_message( to, from, subj,message,attach=nil )
	msg=RMail::Message.new
	msg.header.from=from
	msg.header.subject=subj
	msg.header.to='nathan@allmed.net'
	a=RMail::Message.new
	a.header.add('Content-Type', 'text/html')
	a.body=message
	msg.add_part(a)
	if  attach
	    b=RMail::Message.new
	    b.header.add('Content-Type', 'text/html',nil,'name'=>"Alliance Medical Order #{db_pk}.html" )
	    b.header.add('Content-Disposition', 'attachment',nil, 'filename'=>"Alliance Medical Order #{db_pk}.html" )
	    b.body=attach
	    msg.add_part(b)
	end
	smtp = Net::SMTP.start('mail.allmed.net',25 ) do | smtp |
	    smtp.send_message( msg.to_s, from, to )
	end
    end


    def category
	WebOrderCategory.new( category_id )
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


    def all_authorizations
	authorizations=Array.new
	res=DB.instance.exec("select authorization_id from web_order_authorizations where web_order_id = #{db_pk} order by started_on desc")
	res.each do | row |
	    authorizations.push( NAS::Payment::CreditCard::Authorization.new( row.first.to_i ) )
	end
	authorizations
   end

    def latest_authorization
	all_authorizations.first
    end

    def pending_authorization
	NAS::Payment::CreditCard::BackgroundAuthorization.pending_on_order( self )
    end

    def retry_authorization( card )
	`#{LocalConfig::NAS_LIB_ROOT}payment/credit_card/process-web-order.rb #{self.db_pk} #{card.db_pk}`
    end

    def WebOrder.pending_with_dupkilla( killa )
	orders = WebOrder.matching( 'dupskilla'=> killa,'category_id'=>WebOrderCategory::NEW_ORDER_CATEGORY_ID )
	if orders.empty?
	    return nil
	else
	    return orders.first
	end
    end

    def WebOrder.place( user, ip, payment, cred_card, cart, dupskilla, name, email, phone, bill_address, discount, comments, ship_address=nil )
	data=Hash[
	    'user_id'=>user.db_pk,
	    'ip_addr'=>ip,
	    'payment_method'=>payment,
	    'received_on'=>Time.now,
	    'dupskilla'=>dupskilla,
	    'category_id'=>WebOrderCategory::NEW_ORDER_CATEGORY_ID,
	    'bill_addr_id'=>bill_address.pk,
	    'received_on'=>Time.now,
	    'tax_charged'=>cart.tax(user),
	    'shipping_charged'=>cart.shipping(user),
	    'handling_charged'=>cart.handling(user),
	    'discount_amount'=>cart.total_discount_savings,
	    'contact'=>name,
	    'email'=>email,
	    'comments'=>comments,
	    'phone'=>phone 
	]
	if cart.discounted?
	    data['discount_code_id']=cart.discount_obj.db_pk
	    data['discount_amount']=cart.discount
	end

	if ship_address
	    data['ship_addr_id']=ship_address.pk
	end
	order = WebOrder.new( data  )
	cart.each{ | s | 
	    h=Hash[ 'web_order_id'=>order.pk,'qty'=>s.qty,'code'=>s.sku.code,'descrip'=>s.description,'um'=>s.sku.um,'price'=> user.price_sku(s.sku) ]
	    sk=WebOrderSku.new(h)
	    order.add_sku( sk )
	}

	if cred_card
	    `#{LocalConfig::NAS_LIB_ROOT}payment/credit_card/process-web-order.rb #{order.db_pk} #{cred_card.db_pk}`
	end

	return order
    end

    def WebOrder.new_orders
	NAS::INV::WebOrder.matching_sql('category_id is null')
    end

    def WebOrder.number_in_category( category )
	NAS::DB.instance.singleval("select count(*) from web_order where category_id = #{category.db_pk}")
    end

    def WebOrder.category_index( category, index )
	NAS::INV::WebOrder.matching_sql("category_id  = #{category.db_pk}  order by id asc limit 1 offset #{DB.quote(index)}").first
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

    def authorize_amount( card )
	all_authorizations.each do | auth |
	    return '1.00' if auth.processor_approved && auth.card.card_num == card.card_num
	end
	return total.to_s
    end

    def total
	subtotal + tax_charged 
    end

    def each_sku
	@skus.each{ | s | yield s }
    end

end


end
end
