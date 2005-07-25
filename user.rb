require 'nas/sales_tax'
require 'nas/customer'
require 'nas/anon_user'
require 'nas/db/row'
require 'nas/user/role'
require 'nas/user/option'
require 'nas/user/corp_account'

module NAS


class User <  Customer

    ANON_USER =  AnonUser.new
    ORDER_INFO=Struct.new('OrderInfo', :qty, :date )

    attr_reader :corp_admin_accts, :corp_member_accts
  
    SQL =<<-EOS
	select
	   #{User.fields},
	   #{Role.fields},
	   aca.id,aca.name,
           bca.id,bca.name
        from
           users
              left join ( users_roles join roles on ( users_roles.role_id = roles.id ) ) on ( users_roles.user_id = users.id )
              left join ( corp_users join corp_accounts as aca on ( corp_users.corp_id = aca.id ) ) on ( corp_users.user_id = users.id )
              left join ( corp_account_admins join corp_accounts as bca on ( corp_account_admins.corp_id = bca.id ) ) on ( corp_account_admins.user_id = users.id )
        where
    EOS

    def initialize( array )
	super( array )
	@roles=Array.new
	@corp_member_accts=Array.new
	@corp_admin_accts=Array.new
    end
    private :initialize

    def tax_rate
	rate=super
	if rate
	    if rate > 0
		return rate.to_f/100
	    else
		return 0
	    end
	else
	    return NAS::SalesTax.get_rate( self.zip )
	end
    end

    def corp_member_acct
	corp_member_accts.first
    end

    def login
	self.code
    end

    def web_only?
	self.web_only
    end

    def corp_but_not_admin?
	! @corp_member_accts.empty? && @corp_admin_accts.empty?
    end

    def corp_user?
	! @corp_admin_accts.empty? || ! @corp_member_accts.empty?
    end

    def corp_admin?
	! @corp_admin_accts.empty?
    end

    def corp_acct
	if ! @corp_admin_accts.empty?
	    @corp_admin_accts.first
	elsif ! @corp_member_accts.empty?
	    @corp_member_accts.first
	else
	    nil
	end
    end

    def ordering_history_for_sku( sku )
	ret=Array.new
	history=self.past_skus_ordered[sku.code]
	if history
	    history.each{ | ( qty, days, date ) |
		ret.push( ORDER_INFO.new( qty, date ) )
	    }
	end
	return ret
    end

    def past_skus_ordered
	if ! @past_skus_ordered
	    @past_skus_ordered=Hash.new
	    sql = "select a.code,a.qty,round(extract(epoch from (now()-b.received_on) )/86400), extract(epoch from b.received_on) from web_order_sku a, web_order b where a.web_order_id = b.id and now()-b.received_on < '#{LocalConfig::CORP_LIST_MAX_INTERVAL} days'::interval and b.user_id=#{db_pk} order by b.received_on desc"
	    res=DB.instance.exec( sql )
	    res.each do | tuple |
		ary=@past_skus_ordered[ tuple[0] ]
		if ! ary
		    ary=Array.new
		    @past_skus_ordered[ tuple[0] ]=ary
		end
		ary.push( Array[ tuple[1].to_i, tuple[2].to_i,Time.at( tuple[3].to_i ) ] )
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
		if tupl[1] > inter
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
		    state=self.state.upcase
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

    def quick_list
	return @quicklist if @quicklist
	@quicklist=NAS::INV::QuickList.new( self )
    end

    def items_list
	return @mylist if @mylist
	@mylist=NAS::INV::MyList.new( self )
    end

    def corp_list
	return @corp_list if @corp_list
	acct=nil
	if corp_admin?
	    acct=@corp_admin_accts.first
	elsif corp_user?
	    acct=@corp_member_accts.first
	end
	@corp_list = INV::CorpList.new( acct.db_pk,self ) if acct
 	return @corp_list
    end

    
    def cart
	return @cart if @cart
	return @cart = INV::UserCart.new( self )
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
	sku.price( self )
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

    def valid_password?( pass )
	password == pass.crypt( password )
    end

    def User.initialize_user( res )
	user = User.new( Util.DB2Hash( res, res.result.first.slice( 0...User.num_fields ) ) )
	res.each do | tuple |
	    pos=User.num_fields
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

    def User.create_new( login, pass, email, phone, name, company, addr1, addr2, city, state, zip, country,created_on='now()',web_only=true )
	salt = ''
	2.times do
	    char = ''
	    char = (rand 255).chr until /[a-zA-Z0-9\.]/ =~ char
	    salt << char
	end
	pass=pass.crypt( salt )
	created_on=DB.quote(created_on) if created_on != 'now()'
	wo = web_only ? "'t'" : "'f'"
	sql = 'insert into users ( code,password,email,address1,address2,city,state,zip,phone,country,created_on,web_only ) '
	sql += ' values '
	sql += "( #{DB.quote(login)}, #{DB.quote(pass)},#{DB.quote(email)},#{DB.quote(addr1)},#{DB.quote(addr2)},#{DB.quote(city)},#{DB.quote(state)},"
	sql += "#{DB.quote(zip)},#{DB.quote(phone)},#{DB.quote(country)},#{created_on},#{wo} )"
	NAS::DB.instance.exec( sql )
	User.find( login )
    end

    def User.create( login )
	res=DB.instance.exec("select #{fields} from users where id = #{ ANON_USER.db_pk }")
	tuple=res.result.first
	tuple[ User.field_index('code') ] = login
	h=Util.DB2Hash( res, tuple )
	h.delete('id')
	return User.new( h )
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
            user_timeout = res.result.first.at( User.field_index('timeout') ).to_i
	    if ( ( user_timeout !=0 ) && ( last_req > user_timeout ) ) ||  ( last_req > LocalConfig::WEB_DEFAULT_TIMEOUT )
		DB.instance.exec( "update users set ticket=null where ticket = #{DB.quote( ticket )}" )
		return ANON_USER
	    end
	    return User.initialize_user( res )
        end
	return ANON_USER
    end

    def User.login( user, passwd, ticket )
	ret = ANON_USER
	res =  DB.instance.exec( SQL+"upper( code ) = #{ DB.quote( user.upcase ) }" )
	if ! res.result.empty?
	    crypted_pass = res.result.first.at( User.field_index('password') )
	    return ret if crypted_pass.nil? || crypted_pass.size <= 2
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
	return nil if login.nil? || login.empty?
	res =  DB.instance.exec( SQL+"upper(code) = #{DB.quote( login.upcase )}" )
	if ! res.result.empty?
	    return User.initialize_user( res )
	else
	    return nil
	end
    end

    def User.find_by_email( email )
	res =  DB.instance.exec( SQL+"upper(email) = #{DB.quote( email.upcase )}" )
	if ! res.result.empty?
	    return User.initialize_user( res )
	else
	    return nil
	end
    end

end

end # module NAS


__END__

upgrade via:
ALTER TABLE customers add column email text;
ALTER TABLE customers add column password text;
ALTER TABLE customers add column ticket text;
ALTER TABLE customers add column timeout integer;
ALTER TABLE customers add column created_on timestamp;
UPDATE customers set created_on = now();
alter table customers alter column created_on set not null;
alter table customers alter column created_on set default now();
ALTER TABLE customers add column web_only boolean;
UPDATE customers set web_only='f';
alter table customers alter column web_only set not null;

UPDATE customers set password = ( select users.password from users where users.login = 'nas' ) where code = 'NATHAN';

ALTER TABLE web_order DROP CONSTRAINT "$1";
ALTER TABLE corp_users DROP CONSTRAINT "$2";
ALTER TABLE corp_account_admins DROP CONSTRAINT "$2";
ALTER TABLE my_list_collection DROP CONSTRAINT "$1";
ALTER TABLE user_cart_collection DROP CONSTRAINT "$1";
ALTER TABLE users_roles DROP CONSTRAINT "$2";
ALTER TABLE user_options DROP CONSTRAINT "$2";

DROP TABLE users;

ALTER TABLE customers RENAME to users;

ALTER TABLE web_order add foreign key(user_id) references users(id) match full on delete cascade on update cascade;
ALTER TABLE corp_users add foreign key(user_id) references users(id) match full on delete cascade on update cascade;
ALTER TABLE corp_account_admins add foreign key(user_id) references users(id) match full on delete cascade on update cascade;
ALTER TABLE my_list_collection add foreign key(user_id) references users(id) match full on delete cascade on update cascade;
ALTER TABLE user_cart_collection add foreign key(user_id) references users(id) match full on delete cascade on update cascade;
ALTER TABLE users_roles add foreign key(user_id) references users(id) match full on delete cascade on update cascade;
ALTER TABLE user_options add foreign key(user_id) references users(id) match full on delete cascade on update cascade;
