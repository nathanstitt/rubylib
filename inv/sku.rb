
require 'nas/db'
require 'nas/inv/attribute'


module NAS

module INV

def INV::Price( sku, customer=nil )
    if sku.discounted?
	ret=sku.discount_price
    elsif ( customer )  # DONT EVEN ASK HOW THIS CONVOLUTION OF ASTOUNDING LOGIC CAME TO BE
	if customer.skulevel > 0
	    level = sku.method( 'level' + customer.skulevel.to_s ).call
	    if level && level.to_i > 0
		priceLevel = level.to_s
	    else
		priceLevel = customer.pricelevel.to_s
	    end
	else
	    priceLevel = customer.pricelevel.to_s
	end
	ret=sku.method( 'price' + priceLevel ).call
    else
	ret=sku.price1
    end
    if ! ret
	ret=Money.new
	if customer
	    NAS::Error::Log('0 PRICE',"#{sku.code} (#{sku.db_pk}), has 0 for price for customer #{customer.login}" )
	else
	    NAS::Error::Log('0 PRICE',"#{sku.code} (#{sku.db_pk}), has 0 for price for no customer caller is: #{caller}" )
	end
    end
    ret = sku.price1 if ( ret > sku.price1 && sku.code =~ /WEB/ )
    return ret
end

class LightWeightSKU
    attr_reader :db_pk, :code, :descrip, :um, :price1, :level1, :price2, :level2, :price3, :level3, :price4, :level4, :price5, :level5, :price6, :level6, :discount_price
    attr_accessor :items

    def initialize( id, code, descrip,um, prices )
	( @db_pk, @code, @descrip, @um ) = [ id,code,descrip, um ]
	els=Array.new
	cnt=0
	prices.each{ | el | 
	   if cnt%2 == 0
	       els.push( Money.new(el) )
	   else
	       els.push( el )
	   end
	    cnt+=1
	}
	( @price1, @level1, @price2, @level2, @price3, @level3, @price4, @level4, @price5, @level5, @price6, @level6 ) = els
    end

    def light_weight?
	true
    end

    def price( customer=nil )
	return INV::Price( self, customer )
    end

    def discount_price=(amt)
	@discount_price=Money.new(amt)
    end
    def discounted?
	! @discount_price.nil?
    end

end


class SKU
    DB_TABLE = 'sku'
    DB_SEQ = 'sku_seq'
    DB_FIELDS=Array['id','webonly', 'code', 'descrip', 'um', 'price1', 'level1', 'price2', 'level2', \
	'price3', 'level3', 'price4', 'level4', 'price5', 'level5', 'price6', 'level6','isbn','on_hand']
    include DB::Row

    attr_reader :discount_price

    def initialize( var )
	initialize_vars( var )
	@attribute_values = Array.new
    end

    def qty
	1
    end

    def returned?
	false
    end

    def discount_price=(amt)
	@discount_price=Money.new(amt)
    end

    def discounted?
	@discount_price
    end

    def weight
	return @weight if @weight
	@weight=DB.instance.singleval("select weight from sku_weight where sku_id = #{db_pk}")
	return @weight
    end

    def discontinued?
	( isbn ) && ( ! isbn.empty? ) && ( isbn[0] == 88 ) # X
    end

    def discontinued_with_stock?
	if isbn && isbn.size >=  2
	    str=isbn[ 0..1 ].upcase
	    ( ( str == 'MD' ) || ( str == 'AD' ) )
	else
	    false
	end
    end

    def webonly?
	self.webonly
    end

    def price( customer=nil )
	return INV::Price( self, customer )
    end

    def push_attribute_value( av )
	@attribute_values.push( av )
    end

    def create_clone( new_code )
	matching_skus = SKU.find( new_code,false )
	if matching_skus.empty?
	    h = Hash.new
	    for field in DB_FIELDS.slice(1..DB_FIELDS.length)
		h[field] = self.send( field )
	    end
	    for i in 1..6
		if ( ! h['price' + i.to_s ]  ) ||  ( h['price' + i.to_s ].to_s == ""  )
		    h['price' + i.to_s ] = 0
		end
	    end
	    h['code'] = new_code
	    h['on_hand'] = self.on_hand ? self.on_hand : 0
	    h['isbn'] = self.isbn
	    s=SKU.new( h )
	    s.clone_attributes( self )
	    s
	else
	    false
	end
    end


    def destroy
	DB.instance.exec('delete from ' + DB_TABLE + ' where id = ' + db_pk.to_s )
    end

    def clone_attributes( sku )
	clear_attributes
	DB.instance.exec("insert into sku_attribute_value select '#{db_pk.to_s}',attribute_value from sku_attribute_value where sku=#{sku.db_pk.to_s}");
	@attribute_values = nil
    end
    
    def to_s
	@code
    end

    def clear_attributes
	DB.instance.exec('delete from sku_attribute_value where sku=' + db_pk.to_s );
	@attribute_values = nil
    end
    
    def attributes
	attr = Array.new
	for av in attribute_values
	    attr.push( av.attribute )
	end
    	attr
    end

    def value_for_attribute( attribute )
	for attr_val in attribute_values
	    return attr_val if attr_val.attribute == attribute
	end
	nil
    end

    def values_for_attributes( attribs )
	ret = Array.new
	avs=attribute_values
	for attr in attribs
	    found = false
	    for av in avs
		if av.attribute == attr
		    ret.push( av )
		    found=true
		    break
		end
	    end
	    return nil if ! found
	end
	ret
    end

    def attribute_values
	if ! @attribute_values
	    @attribute_values = Array.new
	    res = DB.instance.exec('select id, attribute_id, value from attribute_value where exists( ' + \
	     'select sku from sku_attribute_value where attribute_value.id = sku_attribute_value.attribute_value and sku = ' + db_pk.to_s + ' )' );
	    res.each do | tuple |
		@attribute_values.push( INV::AttributeValue.new( Util.DB2Hash( res, tuple ) ) )
	    end
	end
	@attribute_values
    end



    def has_attribute?( attr )
	attributes.include?( attr )
    end

    def has_attributes?( attrs )
	our_attrs = attributes
	for attr in attrs
	    if ( ! our_attrs.include?( attr ) )
		return false
		break # superfluous I know
	    end
	end
	true
    end

    def has_attribute_values?( attr_vals )
	our_attr_vals = attribute_values
	for av in attr_vals
	    if ( ! our_attr_vals.include?( av ) )
		return false
		break # superfluous I know
	    end
	end
	true
    end

    def has_attribute_value?( av )
	attribute_values.include? av
    end

    def add_attribute_val( attr )
	for av in attribute_values
	    if av.attribute == attr.attribute
		raise Error.new('sku already has a value for attribute',av.attribute.name )	
	    end
	end
	DB.instance.exec('insert into sku_attribute_value ( sku, attribute_value ) values ( ' + db_pk.to_s + ',' + attr.db_pk.to_s + ')' )
	if @attribute_values
	    @attribute_values.push( attr )
	end
    end

    def rm_attribute_val( attr )
	DB.instance.exec('delete from sku_attribute_value where sku = ' + db_pk.to_s + ' and  attribute_value = ' + attr.db_pk.to_s )
	if @attribute_values
	    @attribute_values.delete( attr )
	end
    end

    def categories
	ret = Array.new
	items.each{ | item |
	    cats = item.categories
	    cats.each{| c | ret.push( c ) if ! ret.include?( c ) }
	}
	ret	
    end

    def items
	if  ! @items
	    @items = Array.new
	    res = DB.instance.exec('select ' + Item::fields + ' from ' + Item::DB_TABLE + ' where exists( ' + \
				   'select item.id from sku_items where sku_items.item = item.id and sku_items.sku  = ' + db_pk.to_s + ')' )
	    res.each do | tuple |
		@items.push( INV::Item.new( Util.DB2Hash( res, tuple ) ) )
	    end
	end
	@items
    end

    def total( customer=nil )
	price( customer )
    end
    
    def SKU.find( code, fuzzy = true )
	skus = Array.new
	sqlstmt = 'select ' + fields + ' from ' + DB_TABLE + ' where code '
	if fuzzy
	    sqlstmt += 'like ' + DB.quote( code.upcase + '%')
	else
	    sqlstmt += '= ' + DB.quote( code.upcase )
	end
	res = DB.instance.exec( sqlstmt )
	res.each do | tuple |
	    skus.push( INV::SKU.new( Util.DB2Hash( res, tuple ) ) )
	end
	skus
    end

    def SKU.find_one( code )
    	return SKU.find( code,false ).first
    end


    def SKU.webonly
	skus = Array.new
	res = DB.instance.exec('select ' + fields + ' from ' + DB_TABLE + ' where webonly = \'t\'' )
	res.each do | tuple |
	    skus.push( INV::SKU.new( Util.DB2Hash( res, tuple ) ) )
	end
	skus
    end


end

end # module inv

end # module NAS
