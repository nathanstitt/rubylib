require 'db'
require 'util'
require 'inv/item_attribute'

module INV

class Item 
    extend DB::Row
    DB_TABLE = 'item'
    DB_SEQ = 'item_seq'
    DB_COLUMN_SPEC = 'item.id, item.code, item.title, item.short_descrip, item.long_descrip'
    db_pk :id
    db_rows :code, :title, :short_descrip, :long_descrip

    def initialize( var )
	initialize_vars( var )
    end

    def categories
	if @categories == nil
	    @categories = Array.new
	    res = DB.instance.exec( 'select ' + Category::DB_COLUMN_SPEC + ' from ' + Category::DB_TABLE + ' where exists ( ' + \
			     'select item_category.item from item_category where item_category.category = category.id and item_category.item = ' + db_pk.to_s + ')' );
	    res.each do | tuple |
		@categories.push( INV::Category.new( Util.DB2Hash( res, tuple ) ) )
	    end
	end
	@categories
    end

    def add_attribute( var)
	ia = Item_Attribute.new( DB.instance.insert \
			   ('insert into item_attributes ( item, attribute, present_order ) values ( ' + db_pk.to_s + ',' + var.db_pk.to_s + ',0)', \
			    INV::Item_Attribute::DB_SEQ ) \
			   );
	if  @attributes != nil
	    @attributes.push ( ia )
	end
	ia
    end

    def rm_attribute( var )
	DB.instance.exec( 'delete from item_attributes where item = ' + db_pk.to_s + ' and id = ' + var.db_pk.to_s );	
	if  @attributes != nil
	    @attributes.delete_if { |x| x.db_pk == var.db_pk }
	end
    end

    def attributes
	if  @attributes == nil
	    @attributes = Array.new
	    res = DB.instance.exec( 'select id,item,attribute,present_order from item_attributes where item = ' + db_pk.to_s + ' order by present_order' )
	    res.each do | tuple |
		@attributes.push( INV::Item_Attribute.new( Util.DB2Hash( res, tuple ) ) )
	    end
	end
	@attributes
    end


    def forbid_attribute_combination( selected, illegal )
	DB.instance.exec( 'insert into illegal_attributes ( item, selected_value, illegal_value ) values ( ' +  \
			 db_pk.to_s + ',' + \
			 selected.db_pk.to_s + ',' + \
			 illegal.db_pk.to_s + ')' );
    end

    def allow_attribute_combination( selected,illegal )
	DB.instance.exec( 'delete from illegal_attributes where item = ' + \
			 db_pk.to_s + ' and selected_value = ' + selected.db_pk.to_s + \
			 ' and illegal_value = ' + illegal.db_pk.to_s );
    end

    def illegal_attributes
	if  @illegal_attributes == nil
	    @illegal_attributes = Array.new
	    res = DB.instance.exec( 'select selected_value,illegal_value from illegal_attributes where item = ' + db_pk.to_s )
	    res.each do | tuple |
		@illegal_attributes.push( \
					 Array[ \
					     INV::Attribute_Value.new( tuple[0].to_i  ), \
					     INV::Attribute_Value.new( tuple[1].to_i  ) \
					 ] \
					 );
	    end
	end
	@illegal_attributes
    end
end

end # module inv
