require 'nas/db/row'
require 'nas/inv/attribute'
require 'delegate'

module NAS

module INV

class ItemAttribute

    DB_TABLE = 'item_attributes'
    DB_SEQ = 'item_attributes_seq'
    DB_FIELDS = Array['id','item_id', 'attribute_id', 'present_order']
    include DB::Row

    def initialize( var )
	initialize_vars( var )
    end

    def attribute
	if ! @attrib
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

end # module NAS
