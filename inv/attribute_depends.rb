
module INV

class AttributeDepends
    DB_TABLE = 'attribute_depends'
    DB_SEQ = 'attribute_depends_seq'
    DB_FIELDS = Array['id','item','attribute_id', 'depends_id']

    def initialize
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
	    @attribute_depends = Attribute.find( @depends_id )
	end
	@attribute_depends
    end


end

end
