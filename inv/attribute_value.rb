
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

    def attribute=( attr )
	self.send('attribute_id=',attr.db_pk)
    end

    def attribute
	Attribute.find( @attribute_id )
    end

    def +(var)
	value + var
    end

    def to_s
	value
    end

    def destroy
	DB.instance.exec( 'delete from ' + DB_TABLE + ' where id = ' + db_pk.to_s )
    end

end

end # module INV
