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

    NAS_LIB_ROOT = '/usr/local/lib/site_ruby/nas/'

    YOUR_PAY_CERT_PATH='/etc/your-pay.pem'
    YOUR_PAY_HOST='secure.linkpt.net'
    YOUR_PAY_PORT=1129
    YOUR_PAY_ID='1001116300'

    SBT_SERVER = 'sbt.office.allmed.net'
      
    LOCATION_NAME='Nathan\'s Development Computer'
    LOCATION_EMAIL='stittn@allmed.net'
    ADMIN_EMAIL='nathan@allmed.net'
    DISPLAY_POLE_PORT = '/dev/null'


    CASH_DRAWER_COMMAND = 'lp -d quene '
    RECEIPT_PRINTER_COMMAND ='lp -d quene '

    PRIMARY_PRINT_SERVER = 'mushroom.office.allmed.net'

    SITE_ADDRESS         = 'http://nas:8080/'
    SITE_ROOT            = '/home/nas/code/allmedweb'
    TAX_UPDATE_FILE = SITE_ROOT + '/salestax/flat.txt'
   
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

    NNTP_REPORTS_SERVER = '192.168.1.1'

    VENDOR_BARCODE_TRUST_TIMES = 3
    SKU_WEIGHT_TRUST_TIMES     = 3
    UPS_WORLDSHIP_IP           = '192.168.1.125'
    UPS_WORLDSHIP_PORT         = 4130
    PICKLIST_PRINTER_COMMAND   = 'lp -d printer'
    PACKSLIP_PRINTER_COMMAND   = 'lp -d printer'
    SCALE_PORT                 = '/dev/ttyS0'

    CORP_LIST_MAX_INTERVAL = 60
    WEB_DEFAULT_TIMEOUT    = 60
    ANON_USER_DB_ID         = 4913

    module SEARCH
	CONFIG             = SITE_CONF + 'htdig.conf'
	MAX_SIZE           = 200000
	DB_PATH            = SITE_ROOT + '/search/'
	ALGORITHMS         = 'synonyms endings metaphone'
	DIG_START          = SITE_ADDRESS + 'search/dig'
	SEARCH_BIN         = "/usr/lib/cgi-bin/htsearch -c #{CONFIG}"
	DIG_BIN            = "/usr/bin/htdig -i -c #{CONFIG}"
	FUZZY_BIN          = "/usr/bin/htdig -c #{CONFIG} -v #{ALGORITHMS}"
	EXACT_WEIGHT       = 1.0
	ENDINGS_WEIGHT     = 0.8
	SYNONYMS_WEIGHT    = 0.5
	LONG_TEMPLATE      = SITE_CONF + 'htdig_long.tmpl'
	SHORT_TEMPLATE     = SITE_CONF + 'htdig_short.tmpl'
	HEADER_TEMPLATE    = SITE_CONF + 'htdig_header.tmpl'
	FOOTER_TEMPLATE    = SITE_CONF + 'htdig_footer.tmpl'
	NOTFOUND_TEMPLATE  = SITE_CONF + 'htdig_notfound.tmpl'
    end

    module DB
	DUMPS_LOCATION   = SITE_ROOT + '/db-dumps'
	MASTER_SERVER    = 'mushroom.office.allmed.net'
	MASTER_USER      = 'backup'
	MASTER_PASS      = 'nejiwj9'
	MASTER_EXPORTS   = [
	    [ 'table_update','id' ],
	    [ 'sku','code'],
	    [ 'customers','code'],
	]

	HOST = ''
	PORT = nil
	OPTIONS = nil
	TTY = nil
	NAME = 'allmed'
	USER = 'allmed'
	PASS = ''
    end

end # module LocalConfig

end # module NAS
  
