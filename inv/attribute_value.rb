
require 'db/row'
require 'inv/attribute'
require 'delegate'

module INV


class Attribute_Value < DelegateClass( Attribute )
	
    extend DB::Row
    DB_TABLE = 'attribute_value'
    DB_SEQ = 'attribute_value_seq'
    db_pk :id
    db_rows :value, :attribute

    def initialize( var )
	initialize_vars( var )
	super( Attribute.new( attribute ) )
    end

end

end # module INV
