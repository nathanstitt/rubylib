require 'nas/db/row'
require 'nas/payment/credit_card/authorization'
require 'nas/payment/credit_card/pending_charge'
require 'nas/payment/credit_card/charge/charge'
module NAS

class Payment

module CreditCard

class Batch

    DB_TABLE = 'cc_batch'
    DB_SEQ = 'cc_batch_seq'
    DB_FIELDS = Array[ 'id','status','authorization_id','amount','TIMEtime_queued','complete','transaction' ]

    include DB::Row

    attr_accessor :authorization

    def initialize( var )
	initialize_vars( var )
	@authorization = Authorization.new( @authorization_id )
	@authorization.charging_amount=@amount
	@transaction=@authorization.charging_transaction if ! @transaction
    end

    def Batch.add( auth,amount)
	Batch.new( Hash[ 'complete'=>'f', 'authorization_id' => auth.db_pk, 'status'=>'pending','amount'=>amount,'time_queued'=>Time.new] )
    end
    
    def Batch.between_dates( first, last )
	sql=<<-EOS
	    select 
	#{fields} 
	from #{DB_TABLE} 
	where
	    time_queued > to_date('#{first.strftime('%d%m%Y')}', 'DDMMYYYY') 
	and
	    time_queued < to_date('#{last.strftime('%d%m%Y')}', 'DDMMYYYY') + interval '1 day'
	and
	    complete='t'
	order by time_queued
	EOS
	res = DB.instance.exec( sql )
	res.each do| row |
	    yield Batch.new( Util.DB2Hash( res, row ) )
	end
    end

    def Batch.incomplete
	res = DB.instance.exec( 'select ' + fields + ' from ' + DB_TABLE + ' where complete=\'f\'')
	res.each do| row |
	    yield Batch.new( Util.DB2Hash( res, row ) )
	end
    end

    def Batch.seconds_running
	secs = DB.instance.singleval('SELECT ' + DB.epoch( '(now()-time_queued)', false ) + ' from cc_batch where complete=\'f\' order by time_queued limit 1');
	if secs
	    secs.to_i
	else
	    0
	end
    end

    def Batch.process_pending
	NAS::Payment::CreditCard::PendingCharge.all { |pc|
	    Batch.new( Hash[ 'complete'=>'f', 'authorization_id' => pc.authorization_id, 'status'=>'pending','amount'=>pc.amount,'time_queued'=>Time.new] )
	    pc.destroy
	}
	system( LocalConfig::NAS_LIB_ROOT + 'payment/credit_card/batch-runner.rb&' )
    end

    def Batch.in_progress?
	if DB.instance.singleval('select count(*) from cc_batch where complete=\'f\'') > 0
	    true
	else
	    false
	end
    end


end

end # module CreditCards

end # module Payment

end # module NAS
