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

    YOUR_PAY_CERT_PATH='/home/nas/code/cc_process/cert.pem'
    YOUR_PAY_HOST='secure.linkpt.net'
    YOUR_PAY_PORT=1129
    YOUR_PAY_ID='1001116300'

    SBT_SERVER = 'sbt.office.allmed.net'

    LOCATION_NAME='Jefferson City Store'
    DISPLAY_POLE_PORT = '/dev/ttyS0'
    CASH_DRAWER_PORT = '/dev/lp0'


    SITE_ROOT            = '/home/nas/code/allmedweb'
    SITE_CONF            = SITE_ROOT + '/conf/'
    MANAGED_FILES_PATH 	 = SITE_ROOT + '/www/mngd/'
    MANAGED_FILES_URL 	 = '/mngd/'
    TEMPLATE_ROOT 	 = SITE_ROOT + '/tmpl/'
    ACCESS_DENY_TEMPLATE = TEMPLATE_ROOT + 'access_deny.html'
    HELP_EMAIL 		 = 'help@allmed.net'
    HTDOCS_ROOT          = SITE_ROOT + '/www'

    LOCAL_NETMASK_REGEX  = Regexp.new( /^192\.168\.0|^12\.10\.125/ )

    HTTP_OK     = 200
    HTTP_404 	= 404
    HTTP_MOVED 	= 302
    HTTP_DENIED = 403

    # type of attributes
    ATTR_MULTI_CHOICE = 1
    ATTR_NUM_PROMPT   = 2
    ATTR_TEXT_PROMPT  = 3

    OP_HIDE_IMG          = 1

    
end # module LocalConfig

end # module NAS
  
