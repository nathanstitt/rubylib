

module LocalConfig

    module DB
	HOST = 'nas.office.allmed.net'
	PORT = nil
	OPTIONS = nil
	TTY = nil
	DB = 'nas'
	USER = 'nas'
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

    DISPLAY_POLE_PORT = '/dev/ttyS0'
    CASH_DRAWER_PORT = '/dev/lp0'
    
end
  
