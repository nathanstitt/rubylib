require 'nas/customer'

module NAS

class Payment

module Method


class CreditCard
    attr_reader :db_pk, :name, :needs, :open_drawer

    def initialize
	@db_pk = 1
	@name = 'Credit Card'
	@needs = Array['Credit Card Processing Transaction #' ]
	@open_drawer = false
	# 'Card Number','CCV','Expiration Month','Expiration Year'
    end

    def get_customer( elements )
	LocalConfig::Accounts.credit_card
    end

    def validate( elements )
	if ( ! elements.empty? ) && ( ! elements.first.empty? )
	    ''
	else
	    'Valid Credit Card Processing Transaction # not entered'
	end
    end

    def transaction_id(elements)
	elements.first
    end

end



class Cash
    attr_reader :db_pk, :name, :needs, :open_drawer

    def initialize
	@db_pk = 2
	@name = 'Cash'
	@needs = Array[ ]
	@open_drawer = true
    end

    def validate( elements )
	''
    end

    def transaction_id(elements)
	''
    end

    def get_customer( elements )
	LocalConfig::Accounts.cash
    end
end


class Check
    attr_reader :db_pk, :name, :needs, :open_drawer
    def initialize
	@db_pk = 3
	@name = 'Check'
	@open_drawer = true
	@needs = Array[ 'Telecheck Transaction #' ]
    end

    def validate( elements )
	if ( ! elements.empty? ) && ( ! elements.first.empty? )
	    ''
	else
	    'Valid Telecheck Transaction # not entered'
	end
    end

    def transaction_id(elements)
	elements.first
    end

    def get_customer( elements )
	LocalConfig::Accounts.check
    end

end



class BillingAcct
    attr_reader :db_pk, :name, :needs, :open_drawer

    def initialize
	@db_pk = 4
	@open_drawer = false
	@name = 'Billing Account'
	@needs = Array[ 'Customer Code' ]
    end


    def get_customer( elements )
	Customer.find( elements.first )
    end

    def transaction_id(elements)
	''
    end

    def validate( elements )
	if ( ! Customer.find( elements.first ) )
	    'Customer does not exist'
	else
	    ''
	end
    end

end



class GiftCertificate
    attr_reader :db_pk, :name, :needs, :open_drawer

    def initialize
	@db_pk = 5
	@open_drawer = false
	@name = 'Gift Certificate'
	@needs = Array[ 'Certificate Code' ]
    end

    def get_customer( elements )
	LocalConfig::Accounts.gift_certificate
    end

    def transaction_id(elements)
	elements.first
    end

    def validate( elements )
	    ''
    end

end

end # module METHOD

end # class Payment

end # module NAS

