require 'db/row'
require 'inv/attribute'
require 'delegate'

module INV

class Item_Attribute <  DelegateClass( Attribute )

    extend DB::Row
    DB_TABLE = 'item_attributes'
    DB_SEQ = 'item_attributes_seq'
    db_pk :id
    db_rows :present_order, :item, :attribute

    def db_fields
	Array['present_order','item','attribute']
    end

    def initialize( var )
	initialize_vars( var )
	super( Attribute.new( attribute ) )
    end

end

end # module INV
