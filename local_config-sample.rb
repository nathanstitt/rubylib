module NAS

module LocalConfig



    def LocalConfig.tax_rate
	if POS::Setting.instance.tax_exempt
	    0
	else
	    POS::Setting.instance.tax_rate
	end
    end

    module Accounts

	def Accounts.cash
	    @cash_acct = Customer.find( 'CASHJC' ) if ! @cash
	    @cash_acct
	end

	def Accounts.credit_card
	    @creditc_acct = Customer.find( 'CHARJC' ) if ! @creditc
	    @creditc_acct
	end

	def Accounts.check
	    Accounts.cash
	end

	def Accounts.gift_certificate
	    Accounts.cash
	end

    end

    NAS_LIB_ROOT             = '/usr/local/lib/site_ruby/nas/'

    YOUR_PAY_CERT_PATH='/home/nas/code/cc_process/cert.pem'
    YOUR_PAY_HOST='secure.linkpt.net'
    YOUR_PAY_PORT=1129
    YOUR_PAY_ID='1001116300'

    TAX_UPDATE_FILE = '/home/nas/code/salestax/flat.txt'
    SBT_SERVER = 'sbt.office.allmed.net'
      
    LOCATION_NAME='Nathan\'s Development Computer'
    LOCATION_EMAIL='stittn@allmed.net'
    DISPLAY_POLE_PORT = '/dev/null'
    CASH_DRAWER_PORT = '/dev/null'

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

    

    module DB
	DUMPS_LOCATION   = SITE_ROOT + '/db-dumps'
	MASTER_SERVER    = 'nas.office.allmed.net'
	MASTER_USER      = 'backup'
	MASTER_PASS      = 'nejiwj9'
	MASTER_EXPORTS   = [
	    [ 'table_update','id' ],
	    [ 'sku','code'],
	]

	HOST = 'nas.office.allmed.net'
#	HOST = '192.168.6.5'

	PORT = nil
	OPTIONS = nil
	TTY = nil
	NAME = 'nas'
#	NAME = 'allmed'
	USER = 'nas'
	PASS = ''
    end

end # module LocalConfig

end # module NAS
  
