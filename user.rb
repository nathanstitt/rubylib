
require 'nas/db/row'
require 'nas/user/role'
require 'nas/user/option'
require 'nas/customer'
require 'nas/user/corp_account'


module NAS

class AnonUser

    attr_reader :db_pk, :login, :password, :timeout, :company, :address1, :address2, :city, :state, :zip, :phone, :country, :disabled, :createdon, :email
    def initialize
	@login = "Anonymous User"
	@db_pk = 0
	@email = @password = @timeout = @company = @address1 = @address2 = @city = @state = @zip = @phone = @country = @disabled = @createdon = ""
    end

    def name           
	'';
    end
    def cart
	INV::AnonCart.new( $r.ticket )
    end
    def corp_user?
	return false
    end
    def corp_admin?
	return false
    end
    def can_order?( sku,qty )
	return true
    end
    def address
	return ''
    end
    def ticket
 	return $r.ticket
    end
    def roles
	return Array.new
    end
    def has_role?( role )
	return false;
    end
    def logged_in?
	return false
    end
    def logout
	return true
    end
    def options
	return Array.new
    end
    def set_option?( option_id,value )
	return false
    end
    def get_option( option_id )
	return nil
    end
    def has_option?( option_id )
	return false
    end
    def has_any_roles?
	return false
    end
    def add_role( role )
	return nil
    end
    def rm_role( role )
	return nil
    end
    def price_sku( sku )
	return sku.price1
    end
    def customer?
	false
    end
end


class User
    DB_TABLE = 'users'
    DB_SEQ = 'users_seq'
    DB_FIELDS = Array[ 'id','login','customer_id','password','ticket','timeout', 'disabled', 'createdon','email' ]
    DEFAULT_TIMEOUT = 1800
    include DB::Row
    ANON_USER =  AnonUser.new

    attr_reader :corp_admin_accts, :corp_member_accts

    SQL =<<-EOS
	select 
	   #{User.fields},
	   #{User::Role.fields},
	   aca.id,aca.name,
           bca.id,bca.name
        from
           users
              left join ( users_roles join roles on ( users_roles.role_id = roles.id ) ) on ( users_roles.user_id = users.id )
              left join ( corp_users join corp_accounts as aca on ( corp_users.corp_id = aca.id ) ) on ( corp_users.user_id = users.id )
              left join ( corp_account_admins join corp_accounts as bca on ( corp_account_admins.corp_id = bca.id ) ) on ( corp_account_admins.user_id = users.id )
        where
    EOS

    def customer?
	! @customer_id.nil?
    end

    def initialize
	@roles=Array.new
	@corp_member_accts=Array.new
	@corp_admin_accts=Array.new
    end

    def corp_user?
	! @corp_admin_accts.empty? || ! @corp_member_accts.empty?
    end

    def corp_admin?
	! @corp_admin_accts.empty?
    end

    def past_skus_ordered
	if ! @past_skus_ordered
	    @past_skus_ordered=Hash.new
	    res=DB.instance.exec("select a.code,a.qty,round(extract(epoch from (now()-b.received_on) )/86400) from web_order_sku a, web_order b where a.web_order_id = b.id and now()-b.received_on < #{LocalConfig::CORP_LIST_MAX_INTERVAL} and b.user_id=#{db_pk} order by b.received_on desc")
	    res.each do | tuple |
		ary=@past_skus_ordered[ tuple[0] ]
		if ! ary
		    ary=Array.new
		    @past_skus_ordered[ tuple[0] ]=ary
		end
		ary.push( Array[ tuple[1].to_i, tuple[2].to_i ] )
	    end
	end
	@past_skus_ordered
    end


    def validate_qty_interval( code,maxqty,inter,qty )
	return false if qty > maxqty
	osku=past_skus_ordered[ code ]
	if osku
	    qty=qty
	    osku.each{ | tupl |
		if tupl.last > inter
		    return true;
		else
		    qty+=tupl.first
		    if qty > maxqty
			return false
		    end
		end
	    }
	    return true
	else
	    return true
	end
    end

    def can_order?( sku,qty=1 )
	if @corp_member_accts.empty?
	    return true;
	else
	    s=corp_list.find( sku )
	    if s && s.extra
		states=s.extra.only_state
		if states && ! states.empty? # check state
		    if self.customer?
			state=self.customer.state.upcase
		    else
			return false
		    end

		    states.split(/\s*,\s*/).each{ | st | return true if st.upcase ==  state }
		    return false
		elsif ( s.extra.max_qty > 0 && s.extra.interval > 0 ) # check qty interval
		    return validate_qty_interval( sku.code, s.extra.max_qty, s.extra.interval, qty )
		else 
		    return true
		end
	    else
		return false
	    end
	end
    end

    def items_list
	if ! @mylist
	    @mylist=NAS::INV::MyList.new( $u.db_pk )
	end
	@mylist
    end

    def corp_list
	acct=nil
	if corp_admin?
	    acct=@corp_admin_accts.first
	elsif corp_user?
	    acct=@corp_member_accts.first
	end
	if acct
	    return INV::CorpList.new( acct.db_pk )
	else
	    return nil
	end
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
        if ! @roles.include? role
            DB.instance.exec( 'insert into users_roles (user_id, role_id ) values ( ' << db_pk.to_s << ',' << role.db_pk.to_s << ')' )
            @roles.push( role )
        end
    end

    def rm_role( role )
	DB.instance.exec( 'delete from users_roles where user_id = ' << db_pk.to_s << ' and role_id = ' << role.db_pk.to_s )
	@roles.delete( role )
    end

    def administer_corp_account( acct )
        if ! @corp_admin_accts.include? acct
            DB.instance.exec( "insert into corp_account_admins ( corp_id,     user_id ) values ( #{acct.db_pk}, #{db_pk} )" )
	    @corp_admin_accts.push( acct )
        end
    end

    def remove_from_corp_account_admin( acct )
	DB.instance.exec( "delete from corp_account_admins where corp_id = #{acct.db_pk} and user_id = #{db_pk}" )
	@corp_admin_accts.delete( acct )
    end

    def add_to_corp_account( acct )
        if ! @corp_member_accts.include? acct
            DB.instance.exec( "insert into corp_users ( corp_id,     user_id ) values ( #{acct.db_pk}, #{db_pk} )" )
	    @corp_member_accts.push( acct )
        end
    end

    def remove_from_corp_account( acct )
	DB.instance.exec( "delete from corp_users where corp_id = #{acct.db_pk} and user_id = #{db_pk}" )
	@corp_member_accts.delete( acct )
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


    def price_sku( sku )
	return sku.price1
    end


    def role_add( role )
	@roles.push( role ) if ! @roles.include? role
    end
  
    def corp_user_add( acct )
	@corp_member_accts.push( acct ) if ! @corp_member_accts.include? acct
    end

    def corp_admin_add( acct )
	@corp_admin_accts.push( acct ) if ! @corp_admin_accts.include? acct
    end

    public :hash_initialize

    def User.initialize_user( res )
	user = User.new
	user.hash_initialize( Util.DB2Hash( res, res.result.first.slice( 0..DB_FIELDS.size-1 ) ) )
	user.db_pk = res.result.first.first.to_i
	res.each do | tuple |
	    pos=User::DB_FIELDS.size
	    if tuple[pos] && ! tuple[pos].empty?
		user.role_add( Role.new( Hash[ 'id'=> tuple[pos].to_i, 'name' => tuple[pos+1], 'description' => tuple[pos+2] ] ) )
	    end
	    pos+=3
	    if tuple[pos] && ! tuple[pos].empty?
		user.corp_user_add( CorpAccount.new( Hash[ 'id'=> tuple[pos].to_i, 'name' => tuple[pos+1] ] ) )
	    end
	    pos+=2
	    if tuple[pos] && ! tuple[pos].empty?
		user.corp_admin_add( CorpAccount.new( Hash[ 'id'=> tuple[pos].to_i, 'name' => tuple[pos+1] ] ) )
	    end
	end
	return user
    end


    def User.load( id )
	if id.is_a? Hash
	    res =  DB.instance.exec( SQL + "users.id = #{DB.quote( id['id'] )}" )
	else
	    res =  DB.instance.exec( SQL + "users.id = #{DB.quote( id )}" )
	end
	   if res.num_tuples > 0
	       return User.initialize_user( res )
	   else
	       return nil
	   end
    end

    def User.reset( last_req, ticket )
        res =  DB.instance.exec( SQL + "users.ticket = #{DB.quote( ticket )}" )
        if res.num_tuples > 0
            user_timeout = res.result.first.at( DB_FIELDS.index('timeout') ).to_i
	    if ( ( user_timeout != 0 ) && ( last_req > user_timeout ) ) || ( last_req > DEFAULT_TIMEOUT )
		return ANON_USER
	    end
	    return User.initialize_user( res )
        end
	return ANON_USER
    end

    def User.login( user, passwd, ticket )
	ret = ANON_USER
	res =  DB.instance.exec( SQL+"lower(login) = #{ DB.quote( user.downcase ) }" )
	if ! res.result.empty?
	    fields = res.result.first
	    crypted_pass = fields.at( DB_FIELDS.index('password') )
	    if crypted_pass == passwd.crypt( crypted_pass )
		ret = User.initialize_user( res )
		if ret
		    ret.ticket = ticket
		end
	    end
	end
	ret
    end

    def User.find( login )
	ret = Array.new
	res =  DB.instance.exec( SQL+"lower(login) = #{DB.quote( login.downcase )}" )
	if ! res.result.empty?
	    return User.initialize_user( res )
	else
	    return nil
	end
    end

end


end # module NAS
