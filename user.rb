
require 'db/row'
require 'user/role'


class AnonUser
    attr_reader :db_pk, :login, :password, :timeout, :company, :name, :address1, :address2, :city, :state, :zip, :phone, :country, :disabled, :createdon
    def initialize
	@login = "Anonymous User"
	@db_pk = 0
	@password = @timeout = @company = @name = @address1 = @address2 = @city = @state = @zip = @phone = @country = @disabled = @createdon = ""
    end

    def ticket
	$r.env_table['BBCOOKIE']
    end

    def roles
	Array.new
    end

    def has_role?( role )
	true
    end

    def logged_in?
	false
    end

    def logout
	true
    end

end


class User
    DB_TABLE = 'users'
    DB_SEQ = 'users_seq'
    DB_FIELDS = Array[ 'id','login','password','ticket', 'timeout', 'company', 'name', 'address1', 'address2', 'city', 'state', 'zip', 'phone', 'country', 'disabled', 'createdon' ]
    DEFAULT_TIMEOUT = 1800
    include DB::Row
    ANON_USER =  AnonUser.new

    def User.reset
	$u = ANON_USER
	last_req = $r.env_table['LAST_REQUEST'].to_i
	if last_req > 0
	    ticket = $r.env_table['BBCOOKIE']
	    res =  DB.instance.exec( 'select ' << fields << ' from users where ( disabled is null or disabled = \'f\' ) and ticket = ' <<  DB.quote( ticket ) )
	    if res.result.size > 0
		user_timeout = res.result.at( 4 ).to_i
		return ANON_USER if ( ( user_timeout != 0 ) && ( last_req > user_timeout ) ) || ( last_req > DEFAULT_TIMEOUT )
		hash = Util.DB2Hash( res, res.result.first )
		$u = new( hash )
	    end
	end
	$u
    end

    def User.login( user, passwd )
	$u = ANON_USER
	res =  DB.instance.exec( 'select ' << fields << ' from users where ( disabled is null or disabled = \'f\' ) and login = ' <<  DB.quote( user ) )
	if ! res.result.empty?
	    fields = res.result.first
	    passwd = passwd.crypt( fields[2] )
	    if passwd == fields[2]
		hash = Util.DB2Hash( res, fields )
		$u = new( hash )
		$u.ticket = $r.env_table['BBCOOKIE']
	    end
	end
	$u
    end

    def logout
	DB.instance.exec( 'update users set ticket=null where ticket = ' << DB.quote( $r.env_table['BBCOOKIE'] ) )
	$u = ANON_USER
    end

    def User.has_role?( role )
	$u.has_role?( role )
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

    def logged_in?
	true
    end
end

