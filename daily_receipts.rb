module NAS



class DailyReceipt
    class Dummy
	attr_accessor :checks, :cash, :credit_cards
	def total
	    checks+cash+credit_cards
	end

    end
    DB_TABLE = 'daily_receipts'
    DB_SEQ = 'daily_receipts_seq'
    DB_FIELDS = Array['id','TIMEdate_covered', 'checks', 'cash', 'credit_cards']
    include DB::Row


    def initialize( var )
	@billing=0
	initialize_vars( var )
    end

    def total
	checks+cash+credit_cards
    end

    def DailyReceipt.find_on_date( date )
	rec = nil
	res = DB.instance.exec( 'select ' + fields + ' from daily_receipts where ' + DB.date_trunc('day','date_covered') + ' = \'' + date.strftime('%Y-%m-%d') + '\'' )
	res.each do | tuple |
	    rec = DailyReceipt.new( Util.DB2Hash( res, tuple ) )
	end
	rec
    end

    def DailyReceipt.find_between_dates( start,finish )
	rec = nil
	row = DB.instance.single_row( "select sum(checks),sum(cash),sum(credit_cards) from daily_receipts where date_covered >= '#{start.strftime('%Y-%m-%d')}' and date_covered <= '#{finish.strftime('%Y-%m-%d')}'")
	if row.empty?
	    return nil
	else
	    ret=DailyReceipt::Dummy.new
	    ret.checks=row[0]
	    ret.cash=row[1]
	    ret.credit_cards=row[2]
	    return ret
	end
    end

end


end # module NAS
