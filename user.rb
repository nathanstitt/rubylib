
require 'db/row'
require 'user/role'

module ID

    class User
	DB_TABLE = 'users'
	DB_SEQ = 'users_seq'
	DB_FIELDS = Array[ 'id','login','password','ticket', 'timeout' ]
	DEFAULT_TIMEOUT = 1800
	include DB::Row


	attr_reader :last_access

	def initialize( var,lastaccess )
	    initialize_vars( var )
	    @last_access = lastaccess.to_i
	    @roles = Hash.new
	    res =  DB.instance.exec( 'select role_id from users_roles_roles where user_id = ' << db_pk.to_s )
	    res.each do | tuple |
		@roles[ tuple.first.to_i ] = true
	    end
	end

	def User.set( id_string, last_access )
	    @user = nil
	    res =  DB.instance.exec( 'select ' << fields << ' from users where ticket = ' <<  DB.quote( var ) )
	    if res.status == DB::TUPLES_OK
		user_timeout = res.result.at( 4 ).to_i
		return nil if user_timeout != 0 && last_access > user_timeout
		return nil if last_access > DEFAULT_TIMEOUT

		hash = Util.DB2Hash( res, res.result.first )
		hash['ticket'] = id_string
		@user = new( hash,last_access )
	    end
	    @user
	end

	def User.get
	    @user
	end

	def User.Login( user, passwd, id_string )
	    @user = nil
	    res =  DB.instance.exec( 'select ' << fields << ' from users where user = ' <<  DB.quote( user ) << ' and password = ' << DB.quote( passwd ) )
	    if res.status == DB::TUPLES_OK
		hash = Util.DB2Hash( res, res.result.first )
		hash['ticket'] = id_string
		@user = new( hash,0 )
		DB.instance.exec( 'update users set ticket = ' << DB.quote( id_string ) )
	    end
	    @user
	end

	def has_role?( role )
	    if @roles.has_key? role
		true
	    else
		false
	    end
	end

	def User.has_role?( role )
	    if @user
		@user.has_role?( role )
	    else
		false
	    end
	end

	def show_file( file )
	    true
	end
    end



end # module ID
