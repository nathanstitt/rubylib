
require 'nas/db/row'
require 'nas/user/role'
require 'nas/user/option'
require 'nas/customer'

module NAS

class AnonUser

    CUSTOMER=NAS::Customer.find( 'WWWCAS' )

    attr_reader :db_pk, :login, :password, :timeout, :company, :address1, :address2, :city, :state, :zip, :phone, :country, :disabled, :createdon, :email
    def initialize
	@login = "Anonymous User"
	@db_pk = 0
	@email = @password = @timeout = @company = @address1 = @address2 = @city = @state = @zip = @phone = @country = @disabled = @createdon = ""
    end

    def customer
	CUSTOMER
    end

    def name
	''
    end

    def cart
        INV::AnonCart.new( $r.ticket )
    end

    def corp_admin?
	false
    end

    def address
	''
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

    def has_any_roles?
        false
    end

    def add_role( role )
        nil
    end

    def rm_role( role )
        nil
    end

    def price_for_sku( sku )
	return Money.new( sku.price1 )
    end

end


class User
    DB_TABLE = 'users'
    DB_SEQ = 'users_seq'
    DB_FIELDS = Array[ 'id','login','customer_id','password','ticket','timeout', 'disabled', 'createdon','email' ]
    DEFAULT_TIMEOUT = 1800
    include DB::Row
    ANON_USER =  AnonUser.new
    attr_reader :corp_admin

    def initialize( var )
	initialize_vars( var )
	@roles = Role.get( self )
	@options = Option.get( self )
    end

    def corp_admin?
	@corp_admin
    end

    def customer
	@customer = Customer.new( customer_id ) if ! @customer
	@customer
    end

    def cart
        if ! @cart
	    @cart = INV::UserCart.new( db_pk )
        end
        @cart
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
	@roles
    end

    def has_any_roles?
        ! @roles.empty?
    end

    def add_role( role )
        if ! has_role?( role )
            DB.instance.exec( 'insert into users_roles (user_id, role_id ) values ( ' << db_pk.to_s << ',' << role.db_pk.to_s << ')' )
            @roles.push( role )
        end
    end

    def rm_role( role )
        if  has_role?( role )
            DB.instance.exec( 'delete from users_roles where user_id = ' << db_pk.to_s << ' and role_id = ' << role.db_pk.to_s )
            @roles.delete( role )
        end
    end

    def has_role?( role )
        @roles.include?( role ) || @roles.include?( Role::MASTER_MODIFY )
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


    def price_for_sku( sku )
	return Money.new( sku.price1 )
    end


    def User.reset( last_req, ticket )
	ret = ANON_USER 
        res =  DB.instance.exec( "select #{fields} from users where ( disabled is null or disabled = 'f' ) and ticket = #{DB.quote( ticket )}" )
        if res.num_tuples > 0
            user_timeout = res.result.at( 4 ).to_i
	    if ( ( user_timeout != 0 ) && ( last_req > user_timeout ) ) || ( last_req > DEFAULT_TIMEOUT )
		return ANON_USER
	    end
            hash = Util.DB2Hash( res, res.result.first )
            ret = User.new( hash )
        end
	ret
    end

    def User.login( user, passwd, ticket )
	ret = ANON_USER
	res =  DB.instance.exec( "select #{User.fields} from users where ( disabled is null or disabled = 'f' ) and lower(login) = #{ DB.quote( user.downcase ) }" )
	if ! res.result.empty?
	    fields = res.result.first
	    passwd = passwd.crypt( fields[3] )
	    if passwd == fields[3]
		hash = Util.DB2Hash( res, fields )
		ret = User.new( hash )
		ret.ticket = ticket
	    end
	end
	ret
    end

    def User.find( login )
	ret = Array.new
	res =  DB.instance.exec( 'select ' << fields << ' from users where lower(login) like \'' + DB.quote( login.downcase,false ) + '%\' order by lower(login)' )
	res.each do | tuple |
	    ret.push( User.new( Util.DB2Hash( res, tuple ) ) )
	end
	ret
    end

end


end # module NAS
