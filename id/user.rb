
require 'db/row'


module ID

    class User
	DB_TABLE = 'users'
	DB_SEQ = 'users_seq'
	DB_FIELDS = Array[ 'id','login', 'ticket' ]
	include DB::Row

	def new

	end
	private :new

	attr_reader :last_access

	def initialize( var,access )
	    res =  DB.instance.exec( 'select * from users where ticket = ' <<  DB.quote( var ) )
	    initialize_vars( Util.DB2Hash( res, res.result.first ) )
	    @last_access = access.to_i
	end

	def User.set( id_string, last_access )
	    @user = new( $r.env_table['BBCOOKIE'],$r.env_table['LAST_REQUEST'] )
	end

	def User.get
	    @user
	end

	def is_admin?( role )
	    true
	end

	def User.is_admin?( role )
	    @user.is_admin?( role )
	end

	def show_file( file )
	    true
	end
    end



end # module ID
