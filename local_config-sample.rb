module NAS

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



    def LocalConfig.tax_rate
	if POS::Setting.instance.tax_exempt
	    0
	else
	    POS::Setting.instance.tax_rate
	end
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

    SBT_SERVER = 'sbt.office.allmed.net'

    LOCATION_NAME='Jefferson City Store'
    DISPLAY_POLE_PORT = '/dev/ttyS0'
    CASH_DRAWER_PORT = '/dev/lp0'
    
end # module LocalConfig

end # module NAS
  
