require 'db/row'
require 'delegate'
require 'util'

module INV


class AttributeType
    attr_reader :name, :db_pk

    def initialize( name,key )
	@name = name
	@db_pk = key
    end


    def AttributeType.get( id )
	case id
	when DEF::ATTR_BOOL
	    ret = BooleanAttributeType.new
	when DEF::ATTR_MULTI_CHOICE
	    ret = MultiChoiceAttributeType.new
	when DEF::ATTR_NUM_PROMPT
	    ret = NumberPromptAttributeType.new
	when DEF::ATTR_TEXT_PROMPT
	    ret = TextPromptAttributeType.new
	else
	    ret = AttributeType.new( 'Unknown',nil )
	end
	ret
    end
end

class BooleanAttributeType < AttributeType
    def initialize
	super( 'Boolean',DEF::ATTR_BOOL )
    end
end


class MultiChoiceAttributeType < AttributeType
    def initialize
	super( 'Muliple Choice',DEF::ATTR_MULTI_CHOICE )
    end
end


class NumberPromptAttributeType < AttributeType
    def initialize
	super( 'Numeric Entry',DEF::ATTR_NUM_PROMPT )
    end
end

class TextPromptAttributeType < AttributeType
    def initialize
	super( 'Textual Entry',DEF::ATTR_TEXT_PROMPT )
    end
end


class Attribute
    extend DB::Row
    DB_TABLE = 'attribute'
    DB_SEQ = 'attribute_seq'
    DB_COLUMN_SPEC = 'attribute.id, attribute.name, attribute.type_id'
    db_pk :id
    db_rows :name, :type_id

    def initialize( var )
	initialize_vars( var )
    end

    def attr_type
	if @attr_type == nil
	    @attr_type = new AttributeType.get( @type_id )
	end
	@attr_type
    end

    def attr_type=(t)
	self.send( "type_id=", t.db_pk.to_i )
    end
    private :type_id
end




end # module INV
