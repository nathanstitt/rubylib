require 'db/row'
require 'delegate'

module INV

class Attribute
    extend DB::Row
    DB_TABLE = 'attribute'
    DB_SEQ = 'attribute_seq'
    db_pk :id
    db_rows :name

    def initialize( var )
	initialize_vars( var )
    end

end




end # module INV
