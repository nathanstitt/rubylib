
require 'db/row'
require 'inv/attribute'

module INV


class AttributeValue

    extend DB::Row
    DB_TABLE = 'attribute_value'
    DB_SEQ = 'attribute_value_seq'
    DB_COLUMN_SPEC = 'attribute_value.id, attribute_value.attribute_id, attribute_value.value'
    db_pk :id
    db_rows :attribute_id, :value

    def initialize( var )
	initialize_vars( var )
    end

    def attribute=( a )
	@attr=a
	if attribute_id != a.db_pk
	    self.send('attribute_id=',a.db_pk)
	end
    end

    def attribute
	if ! @attr
	    @attr=Attribute.find( @attribute_id )
	end
	@attr
    end

    def +(var)
	value + var
    end

    def to_s
	value
    end

    def destroy
	num = DB.instance.singleval( 'select count(*) from sku_attribute_value where attribute_value = ' + db_pk.to_s )
	if num.to_i > 0
	    raise Error.new( 'Unable to delete attribute value', num.to_s << ' sku\'s currenty are using the value' )
	end
	DB.instance.exec( 'delete from ' + DB_TABLE + ' where id = ' + db_pk.to_s )
    end

end

end # module INV
