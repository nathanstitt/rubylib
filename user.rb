
require 'db/row'
require 'user/role'
require 'user/option'

class AnonUser
    attr_reader :db_pk, :login, :password, :timeout, :company, :name, :address1, :address2, :city, :state, :zip, :phone, :country, :disabled, :createdon
    def initialize
	@login = "Anonymous User"
	@db_pk = 0
	@password = @timeout = @company = @name = @address1 = @address2 = @city = @state = @zip = @phone = @country = @disabled = @createdon = ""
    end

    def ticket
	$r.ticket
    end

    def roles
	Array.new
    end

    def has_role?( role )
	false
    end

    def logged_in?
	false
    end

    def lite_display?
	false
    end

    def logout
	true
    end

    def options
	Array.new
    end
    
    def set_option?( option_id,value )
	false
    end

    def get_option( option_id )
	nil
    end

    def has_option?( option_id )
	false
    end

end


class User
    DB_TABLE = 'users'
    DB_SEQ = 'users_seq'
    DB_FIELDS = Array[ 'id','login','password','ticket', 'timeout', 'company', 'name', 'address1',
	'address2', 'city', 'state', 'zip', 'phone', 'country', 'disabled', 'createdon' ]
    DEFAULT_TIMEOUT = 1800
    include DB::Row
    ANON_USER =  AnonUser.new

    def initialize( var )
	initialize_vars( var )
	@roles = Role.get( self )
	@options = Option.get( self )
    end

    def set_option( new_option, value=true )
	opt = get_option( new_option )
	if opt
	    opt.value = value
	else
	    o = Option.add( self, new_option, value )
	    @options[ o.option_id ] = o
	end
    end

    def remove_option( option )
	@options.delete( option.db_pk )
	option.destroy
    end

    def get_option( opt )
	if opt.is_a?( Option ) || opt.is_a?( OptionPossibility )
	    @options[ opt.db_pk ]
	else
	    @options[ opt ]
	end
    end

    def has_option?( option_id )
	@options.has_key? option_id
    end

    def options
	@options.values
    end

    def roles
	@roles.values
    end

    def has_role?( role_id )
	@roles.has_key? role_id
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

    def logged_in?
	true
    end

    def logout
	DB.instance.exec( 'update users set ticket=null where id=' + db_pk.to_s )
    end

    def User.reset( last_req, ticket )
	ret = ANON_USER 
	if last_req > 0
	    res =  DB.instance.exec( 'select ' << fields << ' from users where ( disabled is null or disabled = \'f\' ) and ticket = ' <<  DB.quote( ticket ) )
	    if res.num_tuples > 0
		user_timeout = res.result.at( 4 ).to_i
		return ANON_USER if ( ( user_timeout != 0 ) && ( last_req > user_timeout ) ) || ( last_req > DEFAULT_TIMEOUT )
		hash = Util.DB2Hash( res, res.result.first )
		ret = User.new( hash )
	    end
	end
	ret
    end

    def User.login( user, passwd, ticket )
	ret = ANON_USER
	res =  DB.instance.exec( 'select ' << fields << ' from users where ( disabled is null or disabled = \'f\' ) and login = ' <<  DB.quote( user ) )
	if ! res.result.empty?
	    fields = res.result.first
	    passwd = passwd.crypt( fields[2] )
	    if passwd == fields[2]
		hash = Util.DB2Hash( res, fields )
		ret = User.new( hash )
		ret.ticket = ticket
	    end
	end
	ret
    end

    def User.find( login )
	ret = Array.new
	res =  DB.instance.exec( 'select ' << fields << ' from users where login like \'' + DB.quote( login ) + '%\' order by login' )
	res.each do | tuple |
	    ret.push( User.new( Util.DB2Hash( res, tuple ) ) )
	end
	ret
    end

end

