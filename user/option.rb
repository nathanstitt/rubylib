require 'nas/db/row'
require 'nas/user.rb'
require 'delegate'

module NAS

class User


    class OptionPossibility

	DB_TABLE = 'options'
	DB_SEQ = 'options_seq'
	DB_FIELDS = Array[ 'id','name','description','convertor' ]
	include DB::Row
	alias_method :option_id, :db_pk
	def initialize( var )
	    initialize_vars( var )
	end

	def OptionPossibility.all
	    ret = Array.new
	    res = DB.instance.exec( 'select id,name,description,convertor from options' )
	    res.each do | tuple |
		ret.push( OptionPossibility.new( Util.DB2Hash( res, tuple ) ) )
	    end
	    ret
	end

    end # class OptionPossibility


    class Option 

	DB_TABLE = 'user_options'
	DB_SEQ = 'user_options_seq'
	DB_FIELDS = Array[ 'id','value','option_id','user_id']
	include DB::Row

	def initialize( var )
	    initialize_vars( var )

	    if var.kind_of?( Hash) && var.has_key?( 'name' ) && var.has_key?( 'description' ) && var.has_key?( 'convertor' )
		var['id'] = option_id
	    else
		var = option_id
	    end
	    @poss = OptionPossibility.new( var )
	    meth = @value.method( @poss.convertor )
	    if meth
		@value=meth.call
	    end
	end

	def name
	    @poss.name
	end

	def description
	    @poss.description
	end

	def convertor
	    @poss.convertor
	end

	def Option.get( user )
	    ret = Hash.new
	    res = DB.instance.exec( 'select user_options.id, user_options.value, user_options.option_id, options.name, options.description, options.convertor from user_options, options where user_options.user_id = ' +
				   user.db_pk.to_s + ' and user_options.option_id = options.id' )
	    res.each do | tuple |
		ret[ tuple[2].to_i] = Option.new( Util.DB2Hash( res, tuple ) )
	    end
	    ret
	end

	def Option.add( user, opt, value=true )
	    if opt.is_a?( Option ) || opt.is_a?( OptionPossibility )
		id = opt.option_id
	    else
		id = opt
	    end
$stderr.puts value
$stderr.puts id
$stderr.puts user.db_pk
	    Option.new( Hash[ 'value' => value, 'option_id' => id,'user_id'=>user.db_pk ] )
	end
	
	def option_id
	    @option_id
	end

	def value=( val )
	    super( val.method( convertor ).call )
	end

	def destroy
	    DB.instance.exec( 'delete from user_options where id = ' + db_pk.to_s )
	end
    end # class Option

end # class User


end # module NAS
