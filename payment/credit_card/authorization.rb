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

  
    def charging_transaction
$stderr.puts "select transaction from cc_authorizations where sono = #{DB.quote(@sono)} order by amount desc limit 1"
	@ch_tran = DB.instance.singleval("select transaction from cc_authorizations where sono = #{DB.quote(@sono)} order by amount desc limit 1") if ! @ch_tran
$stderr.puts @ch_tran
	@ch_tran
    end

    def avs_explanation
	avs=@avs_code[ 0...2 ]
	case avs
	when 'YY'
	    'Name/Address matches, zip code matches'
	when 'YN'
	    'Name/Address matches, zip code does not match'
	when 'YX'
	    'Name/Address matches, zip code comparison not available'
	when 'NY'
	    'Name/Address does not match, zip code matches'
	when 'XY'
	    'Name/Address comparison not available, zip code matches'
	when 'NN'
	    'Name/Address comparison does not match, zip code does not match'
	when 'NX'
	    'Name/Address does not match, zip code comparison not available'
	when 'XN'
	    'Name/Address comparison not available, zip code does not match'
	when 'XX'
	    'Name/Address comparisons not available, zip code comparison not available'
	else
	    'Unkown AVS Code'
	end
    end

    def Authorization.with_sono( sono, approved )
	res = DB.instance.exec( 'select ' + fields + ' from ' + DB_TABLE + ' where sono = ' + DB.quote( sono ) + ' and approved = ' + DB.quote( approved ) )
	res.each do| row |
	    yield Authorization.new( Util.DB2Hash( res, row ) )
	end
    end

end

end # module CreditCards

end # module Payment

end # module NAS
