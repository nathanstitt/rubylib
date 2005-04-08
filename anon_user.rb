

module NAS

class AnonUser

    attr_reader :db_pk, :name, :login, :password, :timeout, :company, :address1, :address2, :city, :state, :zip, :phone, :country, :disabled, :createdon, :email, :title

    def initialize
#	@real_acct = NAS::User.new(  )
	@db_pk = LocalConfig::ANON_USER_DB_ID
	@login = "Anonymous User"
	@name = @email = @password = @timeout = @company = @address1 = @address2 = @city = @state = @zip = @phone = @country = @title = "" 
    end

    def valid_password?
	false
    end

    def real_acct
	NAS::User.new( @db_pk )
    end

    def web_only?
	true
    end

    def cart
	INV::AnonCart.new( $r.ticket )
    end
    def corp_user?
	false
    end
    def corp_acct
	nil
    end
    def tax_rate
	0
    end
    def items_list
	nil
    end
    def corp_list
	nil
    end
    def corp_but_not_admin?
	false
    end
    def corp_admin_accts
	Array.new
    end
    def has_payment_terms?
	false
    end
    def reseller?
	false
    end
    def tax_exempt?
	false
    end
    
    def open_billing?
	false
    end
    def pricelevel
	1
    end
    def skulevel
	0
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
    def has_role?( role )
	return false;
    end
    def logged_in?
	return false
    end
    def logout
	return true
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
end

end # module NAS
