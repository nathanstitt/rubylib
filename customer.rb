require 'nas/dbtables/dbtables'
require 'nas/util'

module NAS

class Customer < DBTables::Users

    def initialize( var )
	super( var )
    end

    def address
	ret=address1
	ret += "\n" + address2 if address2 && ! address2.empty?
	return ret
    end

#    def has_payment_terms?
#	( payment_terms.gsub(/\D/,'').to_i > 0 )
#    end

    def reseller?
	salesman=='RS'
    end

    def tax_exempt?
	1 == tax_cert_expiration.to_i
    end
    
    def open_billing?
	if due_days && due_days > 0
	    true
	else
	    false
	end
    end

    def Customer.find( code )
	res =  DB.instance.exec( 'select ' << fields << ' from customers where upper(code) = ' + DB.quote( code.upcase )  )
	if res.num_tuples > 0
	    return Customer.new( Util.DB2Hash( res, res[0] ) )
	else
	    return nil
	end
    end

#     def Customer.each
# 	res = DB.instance.exec( 'select ' << fields << ' from customers order by code' )
# 	res.each do| tuple |
# 	    yield Customer.new( Util.DB2Hash( res, tuple ) )
# 	end
#     end

end

end # module NAS
