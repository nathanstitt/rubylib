require 'db/row'
require 'user.rb'

class User


    class OptionBase

	DB_TABLE = 'options'
	DB_SEQ = 'options_seq'
	DB_FIELDS = Array[ 'id','name','description','convertor' ]
	include DB::Row
	def initialize( var )
	    initialize_vars( var )
	end

    end # class Option


    class Option < OptionBase

	DB_TABLE = 'user_options'
	DB_SEQ = 'user_options_seq'
	DB_FIELDS = Array[ 'id','value']
	include DB::Row

	attr_reader :user

	def initialize( var )
	    initialize_vars( h )
	    if var.kind_of?( Hash) && var.has_key?( 'name') && var.has_key?( 'description') && var.has_key?( 'convertor')
		var['id'] = option_id
	    else
		var = option_id
	    end
	    super( var )
	end

	def Option.get( user )
	    ret = Hash.new

	    res = DB.instance.exec( 'select user_options.id, user_options.value, user_options.option_id, options.name, options.description, options.convertor from user_options, options where user_options.user_id = ' +
				   user.db_pk.to_s + ' and user_options.option_id = options.id' )
	    res.each do | tuple |
		ret[ tuple.first.to_i] = UserOption.new( Util.DB2Hash( res, tuple ) )
	    end
	    ret
	end

	def Option.add( user, option_id, value=true )
	    UserOption.new( Hash[ 'value' => value, 'option_id' => option_id,'user_id'=>user.db_pk ] )
	end

	def value=( val )
	    super( val.method( convertor ).call )
	end

    end # class UserOption
end # class User
