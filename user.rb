
require 'db/row'
require 'user/role'


class AnonUser
    attr_reader :login, :password, :ticket, :timeout

    def initialize
	@login = ''
	@password = ''
	@ticket = ''
	@timeout = ''
    end


    def roles
	Array.new
    end

    def has_role?( role )
	true
    end

end


class User
    DB_TABLE = 'users'
    DB_SEQ = 'users_seq'
    DB_FIELDS = Array[ 'id','login','password','ticket', 'timeout' ]
    DEFAULT_TIMEOUT = 1800
    include DB::Row
    ANON_USER =  AnonUser.new

    def User.set( id_string, last_access )
	@user = ANON_USER
	res =  DB.instance.exec( 'select ' << fields << ' from users where ticket = ' <<  DB.quote( id_string ) )
	if res.result.size > 0
	    user_timeout = res.result.at( 4 ).to_i
	    return ANON_USER if user_timeout != 0 && last_access > user_timeout
	    return ANON_USER last_access > DEFAULT_TIMEOUT
	    hash = Util.DB2Hash( res, res.result.first )
	    hash['ticket'] = id_string
	    @user = new( hash )
	end
	@user
    end

    def User.get
	@user
    end


    def User.login( user, passwd, id_string )
	@user =  ANON_USER

	salt = passwd[0, 2]
	return ANON_USER unless /[a-zA-Z0-9\.]{2}/ =~ salt
	passwd.crypt salt

	res =  DB.instance.exec( 'select ' << fields << ' from users where user = ' <<  DB.quote( user ) << ' and password = ' << DB.quote( passwd ) )
	if res.result.size > 0
	    hash = Util.DB2Hash( res, res.result.first )
	    hash['ticket'] = id_string
	    @user = new( hash )
	    DB.instance.exec( 'update users set ticket = ' << DB.quote( id_string ) )
	end
	@user
    end

    def User.has_role?( role )
	if @user
	    @user.has_role?( role )
	else
	    false
	end
    end


    def initialize( var )
	initialize_vars( var )

	@roles = Hash.new
	res = DB.instance.exec( 'select ' << User::Role.fields << ' from roles,users_roles where roles.id = users_roles.role_id and users_roles.user_id = ' << db_pk.to_s );
	res.each do | tuple |
	    @roles[ tuple.first.to_i ] = User::Role.new( Util.DB2Hash( res, tuple ) )
	end
    end

    def has_role?( role )
	if @roles.has_key? role
	    true
	else
	    false
	end
    end

    def password=( pass )
	salt = ''
	2.times do
	    char = ''
	    char = (rand 255).chr until /[a-zA-Z0-9\.]/ =~ char
	    salt << char
	end
	super( pass.crypt( salt ) )
    end

    def roles
	ret = Array.new
	@roles.each_value {| role | ret.push( role ) }
	ret
    end


end

