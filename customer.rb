require 'nas/db'
require 'nas/util'

module NAS

class Customer 

    DB_TABLE = 'customers'
    DB_SEQ = 'customers_seq'
    DB_FIELDS = Array[ 'id','code', 'company', 'name', 'address1', 'address2', 'city', 'state', 'zip', 'phone','country','pricelevel',
	'skulevel','taxrate','credit_limit','acct_balance','payment_terms','comments','tax_rate','salesman','tax_cert_expiration']
    DEFAULT_TIMEOUT = 1800
    include DB::Row

    def initialize( var )
	initialize_vars( var )
    end

    def address
	ret=address1
	ret += "\n" + address2 if address2 && ! address2.empty?
    end

    def has_payment_terms?
	( payment_terms.gsub(/\D/,'').to_i > 0 )
    end

    def reseller?
	salesman=='RS'
    end

    def Customer.find( code )
	res =  DB.instance.exec( 'select ' << fields << ' from customers where lower(code) = ' + DB.quote( code.downcase )  )
	if res.num_tuples > 0
	    Customer.new( Util.DB2Hash( res, res[0] ) )
	else
	    raise "Unable to find customer #{code}"
	end
    end

    def Customer.each
	res = DB.instance.exec( 'select ' << fields << ' from customers order by code' )
	res.each do| tuple |
	    yield Customer.new( Util.DB2Hash( res, tuple ) )
	end
    end

    def tax_exempt?
	1 == tax_cert_expiration.to_i
    end
end

end # module NAS
