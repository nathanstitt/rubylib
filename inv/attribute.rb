require 'delegate'
require 'nas/db/row'
require 'nas/util'
require 'nas/inv/attribute_value'

module NAS

module INV

class Attribute
    DB_TABLE = 'attribute'
    DB_SEQ = 'attribute_seq'
    DB_FIELDS = Array['id','name','type_id','present_order']
    include DB::Row

    def initialize( var )
	initialize_vars( var )
    end

    def <=>( a )
	if self.present_order && a.present_order
	    self.present_order <=> a.present_order
	else
	    0
	end
    end

    def to_s
	@name
    end

    def Attribute.find( var )
	if var.kind_of?( Fixnum ) || var.kind_of?( String )
	    res = DB.instance.exec( 'select ' + fields + ' from ' + DB_TABLE + ' where id = ' + DB.quote( var.to_s ) )
	    h = Util.DB2Hash( res, res.result.shift )
	else
	    h = var
	end
	
	if  h[ 'type_id' ].kind_of? Array
	    id = h['type_id'].at(0).to_i
	else
	    id = h['type_id'].to_i
	end
	case id
	when LocalConfig::ATTR_MULTI_CHOICE
	    MultiChoiceAttribute.new( h )
	when LocalConfig::ATTR_NUM_PROMPT
	    NumberPromptAttribute.new( h )
	when LocalConfig::ATTR_TEXT_PROMPT
	    TextPromptAttribute.new( h )
	else
	    nil
	end
    end

    def Attribute.all
	a = Array.new
	res = DB.instance.exec( 'select ' + fields + ' from ' + DB_TABLE + ' order by present_order' )
	res.each do | tuple |
	    a.push( INV::Attribute.find( Util.DB2Hash( res, tuple ) ) )
	end
	a
    end
  
    protected :initialize

end

class MultiChoiceAttribute < Attribute
    def initialize( var )
	super( var )
    end

    def pretty_name
	'Multi Choice Attribute'
    end

    def options
	if ! @options
	    @options = Array.new
	    res = DB.instance.exec( 'select ' + AttributeValue.fields + ' from ' + AttributeValue::DB_TABLE + ' where attribute_id = ' + db_pk.to_s + ' order by present_order' )
	    res.each do | tuple |
		@options.push( INV::AttributeValue.new( Util.DB2Hash( res, tuple ) ) )
	    end
	end
	@options
    end

    def move_self_up
	NAS::Util.MoveCollection( Attribute.all, self, true )
    end

    def move_self_down
	NAS::Util.MoveCollection( Attribute.all, self, false )
    end

    def move_value_up( value )
	NAS::Util.MoveCollection( self.options, value, true )
    end


    def move_value_down( value )
	NAS::Util.MoveCollection( self.options, value, false )
    end

    def add_option( option )
	option.attribute = db_pk
	if @options != nil
	    options.push( option )
	end
    end

    def rm_option( option )
	if @options != nil
	    options.delete( option )
	end
	option.destroy
    end
end


class NumberPromptAttribute < Attribute
    def pretty_name
	'Number Prompt Attribute'
    end
    def initialize( var )
	super( var )
    end

end

class TextPromptAttribute < Attribute
    def pretty_name
	'Text Prompt Attribute'
    end
    def initialize( var )
	super( var )
    end

end

end # module INV

end # module NAS
