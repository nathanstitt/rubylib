
require 'nas/db/row'
require 'nas/inv/attribute'

module NAS

module INV

class AttributeValue
    DB_TABLE = 'attribute_value'
    DB_SEQ = 'attribute_value_seq'
    DB_FIELDS = Array[ 'id','attribute_id', 'value', 'present_order' ]


    attr_writer :ordered_item

    include DB::Row

    def initialize( var )
	initialize_vars( var )
    end

    def <=>( av )
	if self.present_order && av.present_order
	    self.present_order <=> av.present_order
	else
	    0
	end
    end

    def to_s
	@value
    end

    def items_having
	if ! @items_having
	    @items_having=Array.new
	    sql = "select #{INV::Item.fields} from item where item.id in ( select d.item from sku_items d where d.sku in ( select a.sku from sku_attribute_value a where a.attribute_value = #{db_pk} ) )"
	    $stderr.puts sql
	    res = DB.instance.exec( sql )
	    res.each do | tuple |
		@items_having.push( INV::Item.new( Util.DB2Hash( res, tuple ) ) )
	    end
	end
	@items_having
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
	if ! items_having.empty?
	    raise Error.new( 'Unable to delete attribute value! Check items_having please!' )
	end
	DB.instance.exec( 'delete from ' + DB_TABLE + ' where id = ' + db_pk.to_s )
    end


    def AttributeValue.all
	a = Array.new
	res = DB.instance.exec( 'select ' + fields + ' from ' + DB_TABLE + ' order by present_order' )
	res.each do | tuple |
	    a.push( INV::AttributeValue.new( Util.DB2Hash( res, tuple ) ) )
	end
	a
    end
	
end

end # module INV

end # module NAS
