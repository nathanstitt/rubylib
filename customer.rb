require 'user'
require 'db'
require 'util'

class Customer 

    DB_TABLE = 'customers'
    DB_SEQ = 'customers_seq'
    DB_FIELDS = Array[ 'id','code', 'company', 'name', 'address1', 'address2', 'city', 'state', 'zip', 'phone','country','pricelevel','skulevel','taxrate','credit_limit','acct_balance','payment_terms','comments' ]
    DEFAULT_TIMEOUT = 1800
    include DB::Row

    def initialize( var )
	initialize_vars( var )
#puts 'New Customer: ' + var.to_s + ' : ' + company.to_s
    end

    def Customer.find( code )
	res =  DB.instance.exec( 'select ' << fields << ' from customers where lower(code) = ' + DB.quote( code.downcase )  )
	if res.num_tuples > 0
	    Customer.new( Util.DB2Hash( res, res[0] ) )
	else
	    nil
	end
    end

end
