require 'db'
require 'inv/item'
require 'inv/attribute'

module INV

class SKU
    extend DB::Row
    DB_TABLE = 'sku'
    DB_SEQ = 'sku_seq'
    db_pk :id
    DB_COLUMN_SPEC = 'sku.id, sku.webonly, sku.code, sku.descrip, sku.um, sku.price1, sku.level1, sku.price2, sku.level2, sku.price3, sku.level3, sku.price4, sku.level4, sku.price5, sku.price6, sku.level6'
    db_rows :webonly, :code, :descrip, :um, :price1, :level1, :price2, :level2, :price3, :level3, :price4, :level4, :price5, :level5, :price6, :level6

    def initialize( var )
	initialize_vars( var )
    end

    def push_attribute_value( av )
	@attributes = Array.new if ! @attributes
	@attributes.push( av )
    end

    def attributes
	ret = Array.new
	for av in attribute_values
	    ret.push( av.attribute )
	end
	ret
    end

    def attribute_values
	if  @attributes == nil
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
	res = DB.instance.exec( 'select ' << DB_COLUMN_SPEC << ' from ' << DB_TABLE << ' where code like ' << DB.quote( code << '%') )
	res.each do | tuple |
	    skus.push( INV::SKU.new( Util.DB2Hash( res, tuple ) ) )
	end
	skus
    end

    def add_attribute_val( attr )
	for av in attribute_values
	    if av.attribute.db_pk == attr.attribute.db_pk
		raise Error.new('sku already has a value for attribute',av.attribute.name )	
	    end
	end
	DB.instance.exec( 'insert into sku_attribute_value ( sku, attribute_value ) values ( ' << db_pk.to_s << ',' << attr.db_pk.to_s << ')' )
	if @attributes != nil
	    @attributes.push( attr )
	end
    end

    def rm_attribute_val( attr )
	DB.instance.exec( 'delete from sku_attribute_value where sku = ' << db_pk.to_s << ' and  attribute_value = ' << attr.db_pk.to_s )
	if @attributes != nil
	    @attributes.delete_if { |x| x.db_pk == attr.db_pk }
	end
    end

    def items
	if  @items == nil
	    @items = Array.new
	    res = DB.instance.exec( 'select ' << Item::DB_COLUMN_SPEC << ' from ' << Item::DB_TABLE << ' where exists( ' << \
				   'select item.id from sku_items where sku_items.item = item.id and sku_items.sku  = ' << db_pk.to_s << ')' )
	    res.each do | tuple |
		@items.push( INV::Item.new( Util.DB2Hash( res, tuple ) ) )
	    end
	end
	@items
    end

end

end # module inv
