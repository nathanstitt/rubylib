require 'db'


module INV

class SKU
    extend DB::Row
    DB_TABLE = 'sku'
    DB_SEQ = 'sku_seq'
    db_pk :id
    db_rows :code, :descrip, :um, :price1, :level1, :price2, :level2, :price3, :level3, :price4, :level4, :price5, :level5, :price6, :level6

    def initialize( var )
	initialize_vars( var )
    end
    
    def attributes
	if  @attributes == nil
	    @attributes = Array.new
	    res = DB.instance.exec \
	    ( 'select id, attribute, value from attribute_value where exists( ' + \
	     'select sku from sku_attribute_value where attribute_value.id = sku_attribute_value.attribute_value and sku = ' + db_pk.to_s + ' )' );
	    res.each do | tuple |
		@attributes.push( INV::Attribute_Value.new( Util.DB2Hash( res, tuple ) ) )
	    end
	end
	@attributes
    end


    def add_attribute( attr )
	DB.instance.exec( 'insert into sku_attribute_value ( sku, attribute_value ) values ( ' + db_pk.to_s + ',' + attr.db_pk.to_s + ')' )
	if @attributes != nil
	    @attributes.push( attr )
	end
    end

    def rm_attribute( attr )
	DB.instance.exec( 'delete from sku_attribute_value where sku = ' + db_pk.to_s + ' and  attribute_value = ' + attr.db_pk.to_s )
	if @attributes != nil
	    @attributes.delete_if { |x| x.db_pk == attr.db_pk }
	end
    end

    def items
	if  @items == nil
	    @items = Array.new
	    res = DB.instance.exec( 'select ' + Item::DB_COLUMN_SPEC + ' from ' + Item::DB_TABLE + ' where exists( ' + \
				   'select item.id from sku_items where sku_items.item = item.id and sku_items.sku  = ' + db_pk.to_s + ')' )
	    res.each do | tuple |
		@items.push( INV::Item.new( Util.DB2Hash( res, tuple ) ) )
	    end
	end
	@items
    end

end

end # module inv
