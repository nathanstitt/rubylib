require 'nas/db'
require 'nas/util'
require 'nas/payment/charge_auth/charge'

module NAS

class Payment

class CreditCardTransaction

    DB_TABLE = 'cc_transactions'
    DB_SEQ = 'cc_transactions_seq'
    DB_FIELDS = Array[ 'id','should_charge','parent','transaction','sono','name','ponum','amount','avs_code','error','TIMEdate_recorded','charged_from','charged_by','comments','approved' ]

    include DB::Row

    attr_accessor :charge_amount

    def initialize( var )
	initialize_vars( var )
    end

    def CreditCardTransaction.matching_sono( sono )
	res = DB.instance.exec( 'select ' + fields + ' from ' + DB_TABLE + ' where sono = ' + DB.quote( sono ) )
	res.each do| row |
	    cct = CreditCardTransaction.new( Util.DB2Hash( res, row ) )
	    if cct.approved
		cct.charge_amount = Money.new( row[1] )
		yield cct
	    end
	end
    end



end

end # class Payment

end # module NAS
