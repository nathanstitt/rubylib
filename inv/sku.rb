require 'db'
require 'inv/item'
require 'inv/attribute'

module INV

class SKU
    DB_TABLE = 'sku'
    DB_SEQ = 'sku_seq'
    DB_FIELDS=Array['id','webonly', 'code', 'descrip', 'um', 'price1', 'level1', 'price2', 'level2', \
	'price3', 'level3', 'price4', 'level4', 'price5', 'level5', 'price6', 'level6']
    include DB::Row

    def initialize( var )
	initialize_vars( var )
	@attributes = Array.new
    end

    def push_attribute_value( av )
	@attributes.push( av )
    end

    def clone_attributes( sku )
	clear_attributes
	DB.instance.exec \
	( 'insert into sku_attribute_value select ' << sku.db_pk.to_s << ',attribute_value from sku_attribute_value where sku=' << db_pk.to_s );
	@attributes = nil
    end
    
    def clear_attributes
	DB.instance.exec \
	( 'delete from sku_attribute_value where sku=' << db_pk.to_s );
	@attributes = nil
    end
    
    def attributes
	ret = Array.new
	for av in attribute_values
	    ret.push( av.attribute )
	end
	ret
    end

    def value_for_attribute( attribute )
	for attr_val in attribute_values
	    return attr_val if attr_val.attribute == attribute
	end
	nil
    end

    def attribute_values
	if ! @attributes
	    @attributes = Array.new
	    res = DB.instance.exec \
	    ( 'select id, attribute_id, value from attribute_value where exists( ' << \
	     'select sku from sku_attribute_value where attribute_value.id = sku_attribute_value.attribute_value and sku = ' << db_pk.to_s << ' )' );
	    res.each do | tuple |
		@attributes.push( INV::AttributeValue.new( Util.DB2Hash( res, tuple ) ) )
	    end
	end
	@attributes
    end

    def SKU.find( code )
	skus = Array.new
	res = DB.instance.exec( 'select ' << fields << ' from ' << DB_TABLE << ' where code like ' << DB.quote( code << '%') )
	res.each do | tuple |
	    skus.push( INV::SKU.new( Util.DB2Hash( res, tuple ) ) )
	end
	skus
    end

    def has_attribute?( attr )
	for oattr in attributes
	    if attr == oattr
		return true
	    end
	end
	false
    end

    def has_attribute_value?( av )
	for oav in attribute_values
	    if av == oav
		return true
	    end
	end
	false
    end

    def add_attribute_val( attr )
	for av in attribute_values
	    if av.attribute == attr.attribute
		raise Error.new('sku already has a value for attribute',av.attribute.name )	
	    end
	end
	DB.instance.exec( 'insert into sku_attribute_value ( sku, attribute_value ) values ( ' << db_pk.to_s << ',' << attr.db_pk.to_s << ')' )
	if @attributes
	    @attributes.push( attr )
	end
    end

    def rm_attribute_val( attr )
	DB.instance.exec( 'delete from sku_attribute_value where sku = ' << db_pk.to_s << ' and  attribute_value = ' << attr.db_pk.to_s )
	if @attributes
	    @attributes.delete( attr )
	end
    end

    def items
	if  ! @items
	    @items = Array.new
	    res = DB.instance.exec( 'select ' << Item::fields << ' from ' << Item::DB_TABLE << ' where exists( ' << \
				   'select item.id from sku_items where sku_items.item = item.id and sku_items.sku  = ' << db_pk.to_s << ')' )
	    res.each do | tuple |
		@items.push( INV::Item.new( Util.DB2Hash( res, tuple ) ) )
	    end
	end
	@items
    end

end

end # module inv
