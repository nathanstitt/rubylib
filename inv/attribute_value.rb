
require 'nas/db/row'
require 'nas/inv/attribute'

module NAS

module INV

class AttributeValue
    DB_TABLE = 'attribute_value'
    DB_SEQ = 'attribute_value_seq'
    DB_FIELDS = Array[ 'id','attribute_id', 'value', 'present_order' ]

    attr_reader :present_order
    attr_writer :ordered_item

    include DB::Row

    def initialize( var )
	initialize_vars( var )
    end

    def present_order=( order )
	if @ordered_item
#	    DB.instance.exec(


	end
    end

    def <=>( av )
	if av.value > @value
	    -1
	elsif av.value < @value
	    1
	else
	    0
	end
    end

    def to_s
	@value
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


    def destroy
	num = DB.instance.singleval( 'select count(*) from sku_attribute_value where attribute_value = ' + db_pk.to_s )
	if num.to_i > 0
	    raise Error.new( 'Unable to delete attribute value', num.to_s << ' sku\'s currenty are using the value' )
	end
	DB.instance.exec( 'delete from ' + DB_TABLE + ' where id = ' + db_pk.to_s )
    end

end

end # module INV

end # module NAS
