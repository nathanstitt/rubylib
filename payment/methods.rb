
require 'customer'

class Payment

module Method


class CreditCard
    attr_reader :db_pk, :name, :needs, :open_drawer

    def initialize
	@db_pk = 1
	@name = 'Credit Card'
	@needs = Array[ ]
	@open_drawer = false
	# 'Card Number','CCV','Expiration Month','Expiration Year'
    end

    def validate( elements )
	''
    end

    def default_account
	LocalConfig::Accounts.credit_card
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

    def default_account
	LocalConfig::Accounts.cash
    end
end


class Check
    attr_reader :db_pk, :name, :needs, :open_drawer
    def initialize
	@db_pk = 3
	@name = 'Check'
	@open_drawer = true
	@needs = Array[ 'Check Number' ]
    end

    def validate( elements )
	''
    end

    def default_account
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

    def default_account
	nil
    end

    def validate( elements )
	if ( ! Customer.find( elements.first ) )
	    'Customer does not exist'
	else
	    ''
	end
    end

end


end

end
