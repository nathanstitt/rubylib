require 'nas/db'
require 'nas/db/row'
require 'nas/payment/methods'

module NAS

class Payment


class Type
    ALL = Array[ 
	Payment::Method::CreditCard.new,
	Payment::Method::Cash.new,
	Payment::Method::Check.new,
	Payment::Method::BillingAcct.new,
	Payment::Method::GiftCertificate.new,
    ]


    def Type.all
	ALL
    end


    def Type.find( key )
	if key.is_a? Numeric
	    method_name = "db_pk"
	else
	    method_name = "name"
	end
	for obj in ALL
	    aMethod = obj.method( method_name )
	    return obj if aMethod.call == key
	end
	nil
    end
end


end # class Payment

end # module NAS


