require 'db/row'
require 'inv/attribute'
require 'delegate'

module INV

class ItemAttribute

    extend DB::Row
    DB_TABLE = 'item_attributes'
    DB_SEQ = 'item_attributes_seq'
    DB_COLUMN_SPEC = 'item_attributes.item_id, item_attributes.attribute_id, item_attributes.present_order'
    db_pk :id
    db_rows :present_order, :item_id, :attribute_id, :value

    def initialize( var )
	initialize_vars( var )
    end

    def attribute
	if @attrib == nil
	    @attrib = Attribute.find( @attribute_id )
	end
	@attrib
    end

    def name
	@attrib.name
    end

    def type
	@attrib.attr_type
    end

end

end # module INV
