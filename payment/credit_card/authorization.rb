require 'nas/db'
require 'nas/util'

module NAS

class Payment

module CreditCard

class Authorization

    DB_TABLE = 'cc_authorizations'
    DB_SEQ = 'cc_authorizations_seq'
    DB_FIELDS = Array[ 'id','should_charge','parent','transaction','sono','name','ponum','amount','avs_code','error','TIMEdate_recorded','charged_from','charged_by','comments','approved' ]
    
    include DB::Row

    attr_accessor :charge_amount
    
    def initialize( var )
	initialize_vars( var )
	@charge_amount=should_charge
    end

    def Authorization.with_sono( sono )
	res = DB.instance.exec( 'select ' + fields + ' from ' + DB_TABLE + ' where sono = ' + DB.quote( sono )  )
	res.each do| row |
	    yield Authorization.new( Util.DB2Hash( res, row ) )
	end
    end

end

end # module CreditCards

end # module Payment

end # module NAS
