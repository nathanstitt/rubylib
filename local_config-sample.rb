

module LocalConfig

    module PG
	HOST = 'nas.office.allmed.net'
	PORT = nil
	OPTIONS = nil
	TTY = nil
	DB = 'nas'
	PASS = ''
    end



    module Accounts

	def Accounts.cash
	    @cash_acct = Customer.find( 'CASH' ) if ! @cash
	    @cash_acct
	end

	def Accounts.credit_card
	    Accounts.cash
	end

	def Accounts.check
	    Accounts.cash
	end

    end



end
  
