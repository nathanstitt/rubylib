require 'nas/db'
require 'nas/util'

module NAS

class Payment

class CreditCard

class Authorization

    DB_TABLE = 'cc_authorizations'
    DB_SEQ = 'cc_authorizations_seq'
    DB_FIELDS = Array[ 'id','should_charge','transaction','sono','amount','name','avs','descrip','allmed_approved','charged_from','charged_by','TIMEdate_recorded','used','status','processor_approved','code','comments' ]

    include DB::Row

    attr_accessor :charge_amount
    
    def initialize( var )
	initialize_vars( var )
	@charge_amount=should_charge
    end

    def charging_transaction
	if charging_authorization
	    charging_authorization.transaction
	else
	    nil
	end
    end

    def batch
	res=DB.instance.exec( "select #{Batch.fields} from cc_batch where charging_authorization_id = #{self.db_pk.to_s} and status='#{Batch::APPROVED}'" )
	if res.num_tuples > 0
	    return Batch.new( Util.DB2Hash( res, res.result.first ) )
	end
	nil
    end

    def charging_authorization
	if ! @ch_tran
	    res=DB.instance.exec("select #{fields} from cc_authorizations where sono = #{DB.quote(@sono)} and amount >= #{DB.quote(@charge_amount)} and used='f' and processor_approved='t' order by amount asc limit 1")
	    res.each do| row |
		@ch_tran=Authorization.new( Util.DB2Hash( res, row ) )
	    end
	end
	@ch_tran
    end

    def avs_explanation
	avs=@avs[ 0...2 ]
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


    def Authorization.all_with_sono( sono )
	sql="select #{fields} from #{DB_TABLE} where sono = #{DB.quote( sono )}"
	res = DB.instance.exec(sql)
	res.each do| row |
	    yield Authorization.new( Util.DB2Hash( res, row ) )
	end
    end

    def Authorization.with_transaction( transaction )
	sql="select #{fields} from #{DB_TABLE} where transaction=#{DB.quote( transaction )}"
	res = DB.instance.exec(sql)
	res.each do| row |
	    yield Authorization.new( Util.DB2Hash( res, row ) )
	end
    end

end

end # module CreditCards

end # module Payment

end # module NAS
