
require 'nas/inv/attribute'
require 'nas/inv/attribute_value'

module NAS

module INV

class AttributeDepends
    DB_TABLE = 'attribute_depends'
    DB_SEQ = 'attribute_depends_seq'
    DB_FIELDS = Array['id','item','attribute_id', 'depends_id']
    include DB::Row

    def initialize( var )
	initialize_vars( var )
    end

    def attribute
	if ! @attribute
	    @attribute = Attribute.find( @attribute_id )
	end
	@attribute
    end

    def depends
	if ! @attribute_depends
	    @attribute_depends = AttributeValue.new( @depends_id )
	end
	@attribute_depends
    end


end

end # module INV

end # module NAS
